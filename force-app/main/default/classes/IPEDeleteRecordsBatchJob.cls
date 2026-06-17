public class IPEDeleteRecordsBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public String whereClause = '';

    public IPEDeleteRecordsBatchJob() {
        this.whereClause =Label.IPE_DELETE_WHERE_CLAUSE;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select Id from Integration_Paperless_Error__c';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        } 
        
        //soql += ' )';

        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<Integration_Paperless_Error__c> errorList){
     
        System.debug('errorList.size() '+errorList.size());

        if(errorList.size() > 0){
            Database.delete(errorList, false);
        }
        
    }
    public void finish(Database.BatchableContext bc){

    }
}