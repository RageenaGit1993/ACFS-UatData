/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_LinkWharfBatchJob
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   10-03-2022   TQDev   							Initial Version

**/

public class ACFS_LinkWharfBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public String whereClause = '';
    
    
    public ACFS_LinkWharfBatchJob(){ 
        
        this.whereClause = Label.TERMINAL_ID_CHANGE_LINK_WHARF;
        
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select id,Name,Job_Type__c,Vessel_Schedule_Identifier__c,Vessel_Schedule__c,Vessel_Schedule_Status__c,Vessel_Schedule_Processed__c,Wharf__c,Wharf_Status__c from ACFS_Container__c ';
        
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }        
        System.debug('@ACFS_LinkWharfBatchJob soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
        List<ACFS_Container__c> containersToUpdate = ACFS_VesselScheduleService.linkWharf(scope,true);
        
        System.debug('@Container to update'+JSON.serialize(containersToUpdate));
        
        try{
            if(!containersToUpdate.isEmpty()){
                Database.update(containersToUpdate,false);
            }  
            
        }Catch(Exception ex){
          
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_LinkWharfBatchJob-containersToUpdate update', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);     
        }   
        
        //Update Vessel Schedules
        Map<Id,Vessel_Schedule__c> vesselScheduleMap = new Map<Id,Vessel_Schedule__c>();
        
        if(!containersToUpdate.isEmpty()){	
            for(ACFS_Container__c container : containersToUpdate){
                Id vesselScheduleId = container.Vessel_Schedule__c;
                if(vesselScheduleId!=null){
                    Vessel_Schedule__c vs = new Vessel_Schedule__c();
                    vs.Id = vesselScheduleId;
                    vs.Terminal_ID_Changed__c = false;
                    vesselScheduleMap.put(vesselScheduleId,vs);
                }
            }	
        }

        try{
            if(!vesselScheduleMap.values().isEmpty()){
                Database.update(vesselScheduleMap.values(),false);
            }  
            
        }Catch(Exception ex){
          
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_LinkWharfBatchJob-vesselSchedules update', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);     
        } 

        
    }
    public void finish(Database.BatchableContext bc){
        
    }
}