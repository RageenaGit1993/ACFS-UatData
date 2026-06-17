/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_LinkVSConfirmedContainersBatchJob
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   01-02-2022   TQDev   							Initial Version

**/

public class ACFS_LinkVSConfirmedContainersBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public String whereClause = '';
    
    
    public ACFS_LinkVSConfirmedContainersBatchJob(){ 
        
        this.whereClause = Label.LINK_VESSEL_SCHEDULE_FOR_CONFIRMED_CONTAINERS_WHERE_CLAUSE;
        
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
      String soql = 'SELECT Id, Name, Job_Type__c, Vessel_Schedule_Identifier__c, Vessel_Schedule__c, Vessel_Schedule_Status__c, Vessel_Schedule_Processed__c, Wharf__c, Wharf_Status__c ' +
              'FROM ACFS_Container__c WHERE Vessel_Schedule_Processed__c = NULL';

       if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
       soql += ' AND ' + this.whereClause;
      }     
        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
        ACFS_VesselScheduleService.linkVesselSchedule(scope);
        
    }
    public void finish(Database.BatchableContext bc){
        
    }
}