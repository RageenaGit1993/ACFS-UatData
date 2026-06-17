public class ACFS_PurgeExceptionLogsBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    
    public ACFS_PurgeExceptionLogsBatchJob() {

    }

    //Start method for the batch
    public Database.QueryLocator start(Database.BatchableContext BC)
    {
        String query = 'select id from Exception_Log__c ';

        if(!Test.isRunningTest()){
            query += 'where LastModifiedDate  != LAST_N_DAYS:'+ Label.Exception_Logs_Purge_Days;
        }

        System.debug('@ACFS_PurgeExceptionLogsBatchJob soql '+JSON.serialize(query));
            
        Database.QueryLocator q = Database.getQueryLocator(query);
        
        return Database.getQueryLocator(query);
    }

    //Execute method for the batch
    public void execute(Database.BatchableContext BC,List<SObject> scope)
    {
        System.debug('Delete count --> '+ scope.size());
        delete scope;
    }

    //Finish method for the batch
    public void finish(Database.BatchableContext BC){}
}