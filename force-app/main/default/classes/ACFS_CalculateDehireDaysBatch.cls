global class ACFS_CalculateDehireDaysBatch implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{

    public String whereClause = '';
    
    public ACFS_CalculateDehireDaysBatch() {     
        
        this.whereClause =Label.ACFS_CALCULATE_DEHIRE_DAYS;  
    }

    //start
    global Database.QueryLocator start(Database.BatchableContext BC){

        /*  */

        String soql = 'select id, Calculated_Dehire_Date__c, Collection_Request_Received__c, Collected_from_Delivery_Location__c, Port__c from ACFS_Container__c';        
        
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }  

        System.debug('@ACFS_CalculateDehireDaysBatch soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }

    //execute
    global void execute(Database.BatchableContext BC, List<ACFS_Container__c> containersList){ 
        
        System.debug('containersList ***--> '+containersList);

        Map<Id,String> portStateMap = new Map<Id,String>();
        Map<String,Set<Date>> publicHolidays = new Map<String,Set<Date>>();     
        List<ACFS_Container__c> containerToUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Address__c portRegion : [Select Id, State_Code__c from ACFS_Address__c where ACFS_Primary_Type__c = 'Port']){
            portStateMap.put(portRegion.Id, portRegion.State_Code__c);
        }

        for(ACFS_Public_Holiday_Routine__mdt holiday : [Select State__c,Holiday_Date__c FROM ACFS_Public_Holiday_Routine__mdt ]){
            Set<Date> dates;
            if(publicHolidays.get(holiday.State__c) == null ){
                dates = new Set<Date>();
                dates.add(holiday.Holiday_Date__c);
                publicHolidays.put(holiday.State__c, dates);
            }else{
                dates = publicHolidays.get(holiday.State__c);
                dates.add(holiday.Holiday_Date__c);
                publicHolidays.put(holiday.State__c, dates);
            }
        }

        if(!containersList.isEmpty()){
            for(ACFS_Container__c container: containersList){

                boolean isListEmpty = publicHolidays.get(portStateMap.get((Id)container.get('Port__c'))) == null ;
                Set<Date> publicHolidayList = !isListEmpty ? publicHolidays.get(portStateMap.get((Id)container.get('Port__c'))) : new Set<Date>();
                
                publicHolidayList.addAll(publicHolidays.get('National'));

                Integer noOfDays = 0;

                System.debug('container ***--> '+container);

                noOfDays = ACFS_ContainerService.getDehireDays(container,publicHolidayList);

                container.put('Calculated_Dehire_Days__c',noOfDays);
                containerToUpdate.add(container);
            }
        }

        if(!containerToUpdate.isEmpty()){

            System.debug('containerToUpdate --> '+containerToUpdate);
            update containerToUpdate;
        }

    }

    //finish
    global void finish(Database.BatchableContext BC){

        System.debug(' ACFS_CalculateDehireDaysBatch Completed !! ');
        CPRDeleteRecordsBatchJob CPRDeleteBatchJob = new CPRDeleteRecordsBatchJob();
        Database.executeBatch(CPRDeleteBatchJob, 10);
    }
}