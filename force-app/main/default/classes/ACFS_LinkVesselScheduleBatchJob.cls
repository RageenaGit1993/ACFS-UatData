public class ACFS_LinkVesselScheduleBatchJob implements
Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public Integer recordsProcessed = 0;
    public List<string> containersList = new List<String>();
    public List<string> statusList = new List<String>();
    public boolean processBasedOnStatus = false;
    public boolean processDelta = false;
    public String whereClause = '';
    public DateTime lastNHours = DateTime.now().addHours(-24);
    public String  htmlBody = '<table border="1" style="border-collapse: collapse"><caption>Request Summary Data</caption><tr><th>Container Number</th><th>Vessel Schedule</th><th>Wharf</th></tr>';
    
    public ACFS_LinkVesselScheduleBatchJob(String status,Date timeStamp){
        processBasedOnStatus = true;
        statusList = status.split(',');
        System.debug('@containersList'+containersList);
    }
    
    public ACFS_LinkVesselScheduleBatchJob(String containerIds){
        
        containersList = containerIds.split(',');
        if(containersList.isEmpty())
            containersList = new List<String>();
        System.debug('@containersList'+containersList);
    }
    
    public ACFS_LinkVesselScheduleBatchJob(boolean processDeltaHours){
        
        processDelta = processDeltaHours;
        String detlaHours = Label.LINK_VESSEL_SCHEDULE_HOURS;
        if(String.isNotBlank(detlaHours)){
            Integer lastXHours = Integer.valueOf(detlaHours);         
            lastNHours = DateTime.now().addHours(lastXHours);
        }
        
        this.whereClause =Label.LINK_VESSEL_SCHEDULE_WHERE_CLAUSE;
        System.debug('@containersList'+containersList);
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select id,Name,Job_Type__c,Vessel_Schedule_Identifier__c,Vessel_Schedule__c,Vessel_Schedule_Status__c,Vessel_Schedule_Processed__c,Wharf__c,Wharf_Status__c from ACFS_Container__c where id=:containersList ';
        Database.QueryLocator q = Database.getQueryLocator(soql);
        System.debug('@processBasedOnStatus'+processBasedOnStatus);
         System.debug('@ or continaer'+JSON.serialize(this.containersList));
        
        if(processBasedOnStatus){
            System.debug('@processBasedOnStatus picked'+JSON.serialize(statusList));
            soql = 'select id,Name,Job_Type__c,Vessel_Schedule_Identifier__c,Vessel_Schedule__c,Vessel_Schedule_Status__c,Vessel_Schedule_Processed__c,Wharf__c,Wharf_Status__c from ACFS_Container__c where Closed__c = false and Vessel_Schedule_Status__c=:statusList';
            q = Database.getQueryLocator(soql);
        }
        
        if(processDelta){
            System.debug('@processBasedOnDelta picked'+JSON.serialize(statusList));
            soql = 'select id,Name,Job_Type__c,Vessel_Schedule_Identifier__c,Vessel_Schedule__c,Vessel_Schedule_Status__c,Vessel_Schedule_Processed__c,Wharf__c,Wharf_Status__c from ACFS_Container__c ';
            
            if(String.isNotBlank(this.whereClause)){
                soql += ' where ' + this.whereClause;
            }
            
            //	if(String.isNotBlank(this.whereClause)){
            //       soql += ' and Vessel_Schedule_Processed__c >=:lastNHours ';
            //    }else{
            //        soql +=  ' where Vessel_Schedule_Processed__c >=:lastNHours ';
            //   }
            System.debug('@processBasedOnDelta where'+JSON.serialize(whereClause));
            System.debug('@processBasedOnDelta lastNHours'+JSON.serialize(lastNHours));
            System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
            q = Database.getQueryLocator(soql);
            
            
        }
      
        
        return q;
    }
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
		ACFS_VesselScheduleService.linkVesselSchedule(scope);
        
    }
    public void finish(Database.BatchableContext bc){
	
      List<AsyncApexJob> jobList = [select Id from AsyncApexJob where 
                                    ApexClass.Name = 'ACFS_LinkVSConfirmedContainersBatchJob' and 
                                    status IN ('Processing','Queued','Preparing','Holding') order by createddate desc LIMIT 1];   
        
      boolean executeBatchJob = jobList.isEmpty();
        
      if(executeBatchJob) {Database.executeBatch(new ACFS_LinkVSConfirmedContainersBatchJob(),200);}
        
      List<AsyncApexJob> jobListWharfs = [select Id from AsyncApexJob where 
                                    ApexClass.Name = 'ACFS_LinkWharfBatchJob' and 
                                    status IN ('Processing','Queued','Preparing','Holding') order by createddate desc LIMIT 1];   
        
      boolean executeLinkWharfBatchJob = jobListWharfs.isEmpty();
        
      if(executeLinkWharfBatchJob){ Database.executeBatch(new ACFS_LinkWharfBatchJob(),200);}        
        
      
    }
}