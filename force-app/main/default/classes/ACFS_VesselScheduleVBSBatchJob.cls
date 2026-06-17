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

public class ACFS_VesselScheduleVBSBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public Integer recordsProcessed = 0;
    public List<string> containersList = new List<String>();
    public List<string> statusList = new List<String>();
    public String whereClause = '';
    public DateTime lastNHours = DateTime.now().addHours(-24);
    public String  htmlBody = '<table border="1" style="border-collapse: collapse"><caption>Request Summary Data</caption><tr><th>Container Number</th><th>Vessel Schedule</th><th>Wharf</th></tr>';
    
    
    public ACFS_VesselScheduleVBSBatchJob(){
  
        this.whereClause =Label.ACFS_VBS_NEXT_N_DAYS;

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

    }
}