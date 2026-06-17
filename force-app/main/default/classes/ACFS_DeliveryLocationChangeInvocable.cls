global with sharing class ACFS_DeliveryLocationChangeInvocable {
    
    @InvocableMethod
    public static List <Results> updateOrderOnContainer(List<Requests> requestList){
        
        System.debug('@ requestList' + JSON.serialize(requestList));
            
        
        Map<Id,Id> containerToOrderIdMap = new Map<Id,Id>();
        Map<String,List<Id>> mapOrderICLtoContainer = new Map<String,List<Id>>();
        Map<String,Id> compositeKeyToOrder = new  Map<String,Id>();
        Map<String,Id> compositeKeyToICL = new  Map<String,Id>();
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        
        for(Requests request: requestList){
            
            String compositeKey = request.orderId + '_' + request.iclId;
            List<Id> containerKeys =  mapOrderICLtoContainer.get(compositeKey);
            if(containerKeys==null){
                containerKeys = new List<ID>();
            }            
            containerKeys.add(request.containerId);
            mapOrderICLtoContainer.put(compositeKey,containerKeys);
            compositeKeyToOrder.put(compositeKey,  request.orderId);
            compositeKeyToICL.put(compositeKey,  request.iclId);
            
            Results response = new Results();
			response.successMessage = 'Successful';
            response.isSuccess = true;
            responseWrapper.add(response);
        }
        
        System.debug('@ mapOrderICLtoContainer'+JSON.serialize(mapOrderICLtoContainer));
         System.debug('@ compositeKeyToOrder'+JSON.serialize(compositeKeyToOrder));
       System.debug('@ compositeKeyToOrder'+JSON.serialize(compositeKeyToICL));
        
        if(mapOrderICLtoContainer.size()>0){
            for(String compositeKey : mapOrderICLtoContainer.keyset()){
                
                Id orderId = compositeKeyToOrder.get(compositeKey);
                Id iclId = compositeKeyToICL.get(compositeKey);
                List<Id> containersIds = mapOrderICLtoContainer.get(compositeKey);
                System.debug('@ orderId'+JSON.serialize(orderId));  
                 System.debug('@ iclId'+JSON.serialize(iclId));  
                 System.debug('@ containersIds'+JSON.serialize(containersIds));  
                System.enqueueJob(new ACFS_DeliveryLocationQueueable(orderId,iclId,containersIds));
            }
        }
        
          System.debug('@ responseWrapper' + JSON.serialize(responseWrapper));
        return responseWrapper; 
    }
    
    public class Requests {
        @InvocableVariable(label='Order Id' description='Please Enter Order Id' required=true)
        public Id orderId;
        
        @InvocableVariable(label='Container Id' description='Please Enter Container Id' required=true)
        public Id containerId;
        
        @InvocableVariable(label='ICL Id' description='Please Enter ICL Id' required=true)
        public Id iclId;
        
    }
    
    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
        @InvocableVariable(label='Success Flag')
        public boolean isSuccess;
    }
}