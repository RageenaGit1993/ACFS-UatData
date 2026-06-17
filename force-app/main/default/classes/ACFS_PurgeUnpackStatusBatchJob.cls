public class ACFS_PurgeUnpackStatusBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public ACFS_PurgeUnpackStatusBatchJob() {

    }

    //Start method for the batch
   public Database.QueryLocator start(Database.BatchableContext BC)
   {
      String query = 'select id from Unpack_Status__c where Unpack_Actual_DateTime_Text__c != null and Unpack_Date__c != LAST_N_DAYS:7';

      System.debug('@ACFS_PurgeUnpackStatusBatchJob soql '+JSON.serialize(query));
        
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
   public void finish(Database.BatchableContext BC){
      ACFS_PurgeExceptionLogsBatchJob purgeExLogsBatch = new ACFS_PurgeExceptionLogsBatchJob();
      DataBase.executeBatch(purgeExLogsBatch, 100); 
   }
}