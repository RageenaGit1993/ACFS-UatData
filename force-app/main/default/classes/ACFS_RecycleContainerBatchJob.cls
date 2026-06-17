public class ACFS_RecycleContainerBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public ACFS_RecycleContainerBatchJob() {}
//Order__r.Customer_Ref__c
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String notRecycled = '%_Closed_%';
        Date recycleDate = date.today().adddays(-8);
        String soql = 'select id,Container_External_Reference__c, Order__c,Order__r.Customer_Ref__c, Container_at_MT_Park__c from ACFS_Container__c where Integration_Sender__c = \'BUNNINGS\' and (NOT Container_External_Reference__c like :notRecycled ) and Container_at_MT_Park__c != null and DAY_ONLY(Container_at_MT_Park__c) = :recycleDate';

       System.debug('recycleDate '+recycleDate);
       System.debug('@ACFS_RecycleContainerBatchJob soql '+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        System.debug('@ACFS_RecycleContainerBatchJob result '+Database.getQueryLocator(soql));
        return q;
    }
    
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
        System.debug('@ACFS_RecycleContainerBatchJob scope '+scope);

        Date recycleDate = System.Today().addDays(-7);
        DateTime dateToFormat = Datetime.now();
        String dateElement = dateToFormat.format('ddMMyyyy');


        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
        List<Order> ordersToUpdate = new List<Order>();

        for(ACFS_Container__c con : scope){
            
            con.Container_External_Reference__c = con.Container_External_Reference__c+'_Closed_'+dateElement;
            containersToUpdate.add(con);
    
            if(con.Order__c != null){
            Order ord = new Order();
            ord.Id = con.Order__c;
            ord.Customer_Ref__c = con.Order__r.Customer_Ref__c+'_Closed_'+dateElement;
            ordersToUpdate.add(ord);  
            }  
            
        } 
        
        try{
            if(!containersToUpdate.isEmpty()){
                System.debug('@ACFS_RecycleContainerBatchJob containersToUpdate '+containersToUpdate);
                Database.update(containersToUpdate,false);
            }  
            if(!ordersToUpdate.isEmpty()){
                Set<Order> orderSet = new Set<Order>();
                orderSet.addAll(ordersToUpdate);
                ordersToUpdate.clear();
                ordersToUpdate.addAll(orderSet);

                System.debug('@ACFS_RecycleContainerBatchJob  ordersToUpdate '+ordersToUpdate);
                Database.update(ordersToUpdate,false);
            }  
            
        }Catch(Exception ex){
          
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_RecycleContainerBatchJob-containersToUpdate update', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);     
        } 
        
    }
    public void finish(Database.BatchableContext bc){
        
    }
}