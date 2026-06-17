/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_VesselScheduleVBSBatchJob
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   01-02-2022   TQDev   							Initial Version

**/

public class ACFS_VesselScheduleVBSDailyBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public Integer recordsProcessed = 0;
    public List<string> containersList = new List<String>();
    public List<string> statusList = new List<String>();
    public String whereClause = '';
    public DateTime lastNHours = DateTime.now().addHours(-24);
    public String  htmlBody = '<table border="1" style="border-collapse: collapse"><caption>Request Summary Data</caption><tr><th>VS Id</th><th>Vessel Name</th><th>Update Needed</th></tr>';
    
    
    public ACFS_VesselScheduleVBSDailyBatchJob(){
  
       

    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select id from Vessel_Schedule__c ';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }        
        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<Vessel_Schedule__c> scope){
        
        ACFS_VesselScheduleVBSService.updateVBSDetails(scope);
        
    }
    public void finish(Database.BatchableContext bc){
        // htmlBody += '</table>';
        // System.debug(recordsProcessed + ' records processed. Shazam!');
        // Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        // String[] toAddresses = Label.VS_JOB_EMAIL_ADDRESS.split(',');
        // mail.setToAddresses(toAddresses);
        // mail.setSubject('ACFS_VesselScheduleVBSDailyBatchJob Summary: ' + System.now());
        // mail.setHtmlBody(htmlBody);
        
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}