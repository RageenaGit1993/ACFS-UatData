public class ACFS_CustomerContainerTotalBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public String whereClause = '';

    public ACFS_CustomerContainerTotalBatchJob() {
        this.whereClause =Label.ACFS_TOTAL_CONTAINERS_WITH_CUSTOMER;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = 'select Id from account where id in (select Billing_Party__c from ACFS_Container__c where Billing_Party__c != null';
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' and ' + this.whereClause;
        }   
        
        soql += ' )';

        //String soql = 'select Id from account where id = \'0012w00000gJ9lfAAC\'';

        System.debug('@processBasedOnDelta soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<Account> customerList){        
        
        System.debug('Customer List'+customerList.size());

        ACFS_ContainerCountService.updateCustomerContainerDetails(customerList);
        
    }
    public void finish(Database.BatchableContext bc){

    }
}