public class ACFS_PlatformEventUsageMetricBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public Database.QueryLocator start(Database.BatchableContext bc) {
		return Database.getQueryLocator([select id from User limit 1]);
    }
    public void execute(Database.BatchableContext bc, List<User> scope){
        System.debug('scope'+scope);
       
        
        	List<PlatformEventUsageMetric> peums = [SELECT Id, ExternalId, Name, StartDate, EndDate, Value FROM 
                 PlatformEventUsageMetric where Name in( 'PLATFORM_EVENTS_DELIVERED','PLATFORM_EVENTS_PUBLISHED') 
                 order by EndDate desc limit 2];
        
       		List<ACFS_PlatformEventUsageMetric__c> toUpdate = ACFS_PlatformEventUsageMetricService.updatePlatformEventUsageMetric(peums);
			System.debug('@ toUpdate' + toUpdate);
            if(!toUpdate.isEmpty()){    
            	List<Database.SaveResult> saveResults = Database.insert(toUpdate, false);
                system.debug('@ Save saveResults'+ JSON.serialize(saveResults));
            } 

        
    }
    public void finish(Database.BatchableContext bc){
      	String collectPLEvenntMatricString = Label.COLLECT_PL_EVENT_USAGE_METRIC;
        boolean collectMatric = String.isNotBlank(collectPLEvenntMatricString) && collectPLEvenntMatricString.equalsIgnoreCase('TRUE');
        
        if(collectMatric){
		Decimal minutesFromNow=60;

        String jobName = 'Collect Platform Event Matric Schedule '+ system.now().getTime();
            
        //Schedule the next job, and give it the system time so name is unique
        System.scheduleBatch(new ACFS_PlatformEventUsageMetricBatchJob(), jobName, minutesFromNow.intValue());  
        }
    }
}