public class ACFS_DeliveryLocationQueueable implements Queueable{
    public Id orderId;
    public Id iclId;
    public List<Id> containerIds = new List<Id>();
    
       
    public ACFS_DeliveryLocationQueueable(Id orderId,Id iclId, List<Id> containers){
        this.orderId = orderId;
        this.iclId = iclId;
        this.containerIds = containers;
    }
    

    
    public void execute(QueueableContext qc){
        
       
        //Sync the containers
        try{
            List<ACFS_Container__c> containerToUpdate = new List<ACFS_Container__c>();
            
            //Get Order Information
            List<Order> orders = [select id,AccountId,Timezone__c,EffectiveDate,Status,Customer_Ref__c,
                                  			CC_Order_Status__c,Total_Number_Of_Containers__c, Order_Received_Text__c,
                                  			Order_Received__c,Order_Received_Date__c, Order_Received_Time__c  
                                  				from Order where id=:this.orderId limit 1];
            
            if(!orders.isEmpty()){
                 //Get ICL Information
                 Order order = orders.get(0);
                 List<ACFS_Integration_Customer_Lookup__c> icls = [select id,Port_Timezone__c,SFDC_Account_Record__c 
                                                                                                  from ACFS_Integration_Customer_Lookup__c where id=:this.iclId limit 1];
                
                if(!icls.isEmpty()){
                    ACFS_Integration_Customer_Lookup__c icl = icls.get(0);
                    
                    Order newOrder = new Order();
                    newOrder.AccountId = icl.SFDC_Account_Record__c;
                    newOrder.Timezone__c = icl.Port_Timezone__c;
                    newOrder.EffectiveDate = System.today();
                    newOrder.Status = 'Draft';
                    newOrder.Customer_Ref__c = order.Customer_Ref__c;
                    newOrder.Order_Received_Text__c = order.Order_Received_Text__c;
                    newOrder.Order_Received__c = 	  order.Order_Received__c;
                    newOrder.Order_Received_Date__c = order.Order_Received_Date__c;
                    newOrder.Order_Received_Time__c = order.Order_Received_Time__c;
                    updateOrderDetails(newOrder);
                    
                  	Database.insert(newOrder, false);
                    
                    System.debug('Order' + newOrder);
                    System.debug('Order' + newOrder.id);
                    System.debug('containerIds' + containerIds);
                    if(newOrder.Id != null){
                        for(Id containerId : containerIds){
                            ACFS_Container__c container = new ACFS_Container__c();
                            container.id = containerId;
                            container.Order__c = newOrder.Id;
                            containerToUpdate.add(container);
                        }
                        
                    }
                    
                    
                }
                
            }
           
            
            //Loop through container

            if(containerToUpdate.size()>0){

                Database.update(containerToUpdate, false);
            }
           // 
        }Catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_DeliveryLocationQueueable', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);  
        }
        
    }
    
    public void updateOrderDetails(Order order){
        
        List<ACFS_Container__c> containers = [select id,CC_Order_Status__c from ACFS_Container__c where id=:this.containerIds];
                                        // add the value/shipment in the map to a list so we can update it
                                Integer readyCount = 0;                             
                                Integer submittedCount = 0;
                                Integer confirmedCount = 0;
                                Boolean deliveryLocationMismatch = false;
                                
                                for(ACFS_Container__c container: containers){
                                    
                                    //check Status
                                    String status = container.CC_Order_Status__c;
                                    if(String.isNotBlank(status) && status.equalsIgnoreCase('Ready To Be Submitted')) {
                                        readyCount++;
                                    }
                                    
									if(String.isNotBlank(status) && status.equalsIgnoreCase('Submitted')) {
                                        submittedCount++;
                                    }
                                    
									if(String.isNotBlank(status) && status.equalsIgnoreCase('Confirmed')) {
                                        confirmedCount++;
                                    }
                                    
                                }
        
        	order.Total_Number_Of_Containers__c = containers.size();
        	order.Containers_Ready_To_Be_Submitted__c = readyCount;
            order.Submitted_Containers__c = submittedCount;
            order.Confirmed_Containers__c = confirmedCount;

    }
    
}