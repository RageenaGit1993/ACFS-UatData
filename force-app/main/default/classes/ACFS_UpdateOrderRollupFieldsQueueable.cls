/**
* @description       : Queueable class to update rollup fields.
* @author            : TQDev
* @group             : 
* @last modified on  : 02-01-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author  Modification
* 1.0   01-28-2021   TQDev   Initial Version
* 2.0   02-01-2021   TQDev   **/
public class ACFS_UpdateOrderRollupFieldsQueueable implements Queueable {
    public Set<Id> setOfOrdersToProcess = new Set<Id>();  
    
    
    /**
* @description : Constructor to set Edo container Ids. 
* @author : TQDev | 01-28-2021 
* @param : Order Ids
**/
    public ACFS_UpdateOrderRollupFieldsQueueable(Set<Id> setOfOrdersToProcess){
        this.setOfOrdersToProcess = setOfOrdersToProcess;
    }
    
    /**
* @description : Update Roll up field on Order
* @author : TQDev | 01-28-2021 
* @param : 
**/
    public void execute(QueueableContext context) {
        
        try{ 
            
            Set<id> orderIds = this.setOfOrdersToProcess;
            List<Order> ordersToUpdate = new List<Order>();
            
            if(orderIds!=null && !orderIds.isEmpty()){
                // get a map of the Orders with the number of items
                Map<id,Order> orderMap = new Map<id,Order>([select id, Total_Number_Of_Containers__c,Containers_Ready_To_Be_Submitted__c,Confirmed_Containers__c,  
                                                            Submitted_Containers__c, Delivery_Location_Mismatch__c 
                                                            from Order where id IN :orderIds]);
                
                List<ACFS_Container__c> containersList = [select id,Order__c,CC_Order_Status__c, Delivery_Location__c from ACFS_Container__c where Order__c=:orderIds limit 50000];
                
                Map<id,List<ACFS_Container__c>> orderToContainerMap = new Map<id,List<ACFS_Container__c>>();
                
                for(ACFS_Container__c container: containersList){
                    List<ACFS_Container__c> containerList = orderToContainerMap.get(container.Order__c);
                    if(containerList==null){
                        containerList = new List<ACFS_Container__c>();
                        orderToContainerMap.put(container.Order__c, containerList);
                    }
                    containerList.add(container);
                }
                
                
                
                // query the orders  and the related inventory items and add the size of the inventory items to the shipment's items__c
                for (Id orderId : orderIds) {
                    
                    List<ACFS_Container__c> childContiners = orderToContainerMap.get(orderId);
                    if(childContiners == null) continue;
                    
                    Decimal preTotalCount = orderMap.get(orderId).Total_Number_Of_Containers__c;
                    orderMap.get(orderId).Total_Number_Of_Containers__c = childContiners.size();                     
                    Integer totalCount = childContiners.size();
                    
                    // add the value/shipment in the map to a list so we can update it
                    Integer readyCount = 0;                             
                    Integer submittedCount = 0;
                    Integer confirmedCount = 0;
                    Boolean deliveryLocationMismatch = false;
                    Set<Id> deliveryLocations = new Set<Id>();
                    
                    for(ACFS_Container__c container: childContiners){
                        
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
                        
                        //get delivery location
                        deliveryLocations.add(container.Delivery_Location__c);
                        
                        
                    }
                    
                    //Check if there is any change                                
                    Decimal preReadyCount = orderMap.get(orderId).Containers_Ready_To_Be_Submitted__c;
                    Decimal preSubmitCount = orderMap.get(orderId).Submitted_Containers__c;
                    Decimal preConfirmedCount = orderMap.get(orderId).Confirmed_Containers__c;
                    
                    boolean readyCountChange = (preReadyCount!=null)?(preReadyCount.intValue()!=readyCount?true:false):true;
                    boolean submitCountChange = (preSubmitCount!=null)?(preSubmitCount.intValue()!=submittedCount?true:false):true;
                    boolean confirmedCountChange = (preConfirmedCount!=null)?(preConfirmedCount.intValue()!=confirmedCount?true:false):true; 
                    boolean totalCountChange = (preTotalCount!=null)?(preTotalCount.intValue()!=totalCount?true:false):true;
                    
                    //Set the count
                    orderMap.get(orderId).Containers_Ready_To_Be_Submitted__c =readyCount;
                    orderMap.get(orderId).Submitted_Containers__c =submittedCount;
                    orderMap.get(orderId).Confirmed_Containers__c =confirmedCount;                                
                    
                    
                    //If delivery locations match for all containers including null value 
                    //the size of  the set should be 1
                    boolean preDelLocMisMatch =  orderMap.get(orderId).Delivery_Location_Mismatch__c;                                                               
                    orderMap.get(orderId).Delivery_Location_Mismatch__c = (deliveryLocations.size()>1);
                    boolean curDelLocMisMatch =  orderMap.get(orderId).Delivery_Location_Mismatch__c;
                    
                    boolean delLocMismatchChanged = (preDelLocMisMatch!=null)?(preDelLocMisMatch!=curDelLocMisMatch?true:false):true; 
                    
                    boolean updateOrder = totalCountChange || readyCountChange || submitCountChange || confirmedCountChange || delLocMismatchChanged;
                    
                    if(updateOrder){
                        ordersToUpdate.add(orderMap.get(orderId));                          
                    }
                    
                }
                
                
                
                if(!ordersToUpdate.isEmpty()) {
                    Database.update(ordersToUpdate, false);                                    
                }  
                
            }
        }catch(Exception exp){
            System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_UpdateOrderRollupFieldsQueueable', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog); 
        }    
        
    }
    
}