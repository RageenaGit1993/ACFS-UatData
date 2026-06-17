/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_ContainerServiceTest
* @group             : 
* @last modified on  : 10-18-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   11-27-2020   TQDev   							Initial Version
* 2.0	 02-16-2020   TQDev								Update CES Timezone method
**/

public class ACFS_ContainerAutoSubmissionBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public Integer recordsProcessed = 0;
    public List<string> containersList = new List<String>();
    public List<string> statusList = new List<String>();
    public String whereClause = '';
    public DateTime lastNHours = DateTime.now().addHours(-24);
    public String  htmlBody = '<table border="1" style="border-collapse: collapse"><caption>Request Summary Data</caption><tr><th>Container Number</th><th>Vessel Schedule</th><th>Wharf</th></tr>';
    
    
    public ACFS_ContainerAutoSubmissionBatchJob(){
  
        this.whereClause =Label.CONTAINER_AUTO_SUBMISSION_WHERE_CLAUSE;

    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select id,Name,CC_Order_Status__c,CC_Auto_Submit_Processed_Date__c from ACFS_Container__c ';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }        
        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
        try{
            for(ACFS_Container__c container: scope){
                container.CC_Order_Status__c = 'Ready to be Submitted';
                container.CC_Auto_Submit_Processed_Date__c = System.now();
            }
            
            Database.update(scope, false);

            if(scope.size()>0){
                for(ACFS_Container__c container : scope){
                    htmlBody += '<tr><td>' + container.Name + '</td><td>' + container.CC_Order_Status__c + '</td><td>' + container.CC_Auto_Submit_Processed_Date__c + '</td></tr>';
                }
                
            }
            
        }Catch(Exception exp){
             System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_ContainerAutoSubmissionBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog); 
        }
        
    }
    public void finish(Database.BatchableContext bc){
        htmlBody += '</table>';
        System.debug(recordsProcessed + ' records processed. Shazam!');
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = Label.VS_JOB_EMAIL_ADDRESS.split(',');
        mail.setToAddresses(toAddresses);
        mail.setSubject('ACFS_ContainerAutoSubmissionBatchJob Summary: ' + System.now());
        mail.setHtmlBody(htmlBody);
        
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}