public class CPRDeleteRecordsBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public String whereClause = '';

    public CPRDeleteRecordsBatchJob() {
        this.whereClause =Label.CPR_DELETE_WHERE_CLAUSE;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select Id from CPR_Staging__c';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        } 
        
        //soql += ' )';

        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<CPR_Staging__c> recordsList){
     
        System.debug('recordsList.size() '+recordsList.size());

        if(recordsList.size() > 0){
            Database.delete(recordsList, false);
        }
        
    }
    public void finish(Database.BatchableContext bc){

        System.debug(' CRPDeleteRecordsBatchJob Completed !! ');
        IPEDeleteRecordsBatchJob IPEDeleteBatchJob = new IPEDeleteRecordsBatchJob();
        Database.executeBatch(IPEDeleteBatchJob, 100);

    }
}