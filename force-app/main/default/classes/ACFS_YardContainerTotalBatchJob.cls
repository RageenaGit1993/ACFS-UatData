public class ACFS_YardContainerTotalBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public String whereClause = '';

    public ACFS_YardContainerTotalBatchJob() {
        this.whereClause =Label.ACFS_TOTAL_CONTAINERS_AT_YARD;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select Id from ACFS_Location__c where id IN (select ACFS_Current_Yard__c from ACFS_Container__c where ACFS_Current_Yard__c != null';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' and ' + this.whereClause;
        } 
        
        soql += ' )';

        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<ACFS_Location__c> locationList){
     
        System.debug('locationList.size() '+locationList.size());

        ACFS_ContainerCountService.updateLocationContainerDetails(locationList);
        
    }
    public void finish(Database.BatchableContext bc){

    }
}