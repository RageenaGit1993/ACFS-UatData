global with sharing class ACFS_GetListOfContainers {
    
    @InvocableMethod
    public static List <Results> getWhereClause(List<Requests> requestList){
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        
        for(Requests request: requestList){
		String whereClause = ' CC_Status__c NOT IN (\'Closed\',\'Cancelled\') ';
            
        String operation = request.operation;
            
            if(String.isNotBlank(operation) && operation.equalsIgnoreCase('Delivery')){
                 whereClause+= ' and Container_at_Delivery_Location__c = null ';
                if(String.isNotBlank(request.deliveryStatus)) {               
    
                   String schedulingStatus =  request.deliveryStatus.replaceAll(';', '\',\'');               
                    whereClause+= ' and Scheduling_Status__c in (' + '\'' + schedulingStatus + '\' )'; 
              
              }            
              if(request.requestedDate!=null){
                    string dtStr = Datetime.newInstance(request.requestedDate.year(), request.requestedDate.month(), request.requestedDate.day()).format('yyyy-MM-dd');
                    
                    whereClause+= ' and Required_Date__c = ' + dtStr;                 
              }
              if(String.isNotBlank(request.deliveryLocation))
                 whereClause+= ' and Delivery_Location__c =' + '\'' + request.deliveryLocation + '\' ';                  
            }

            if(String.isNotBlank(operation) && operation.equalsIgnoreCase('Collection')){
                
               whereClause+= ' and Collected_from_Delivery_Location__c =null and Container_at_Delivery_Location__c != null '; 
                    
                if(String.isNotBlank(request.collectionStatus)) {               
    
                   String schedulingStatus =  request.collectionStatus.replaceAll(';', '\',\'');               
                    whereClause+= ' and Collection_Status__c in (' + '\'' + schedulingStatus + '\' )'; 
              
              }            
              if(request.collectionDate!=null){
                    string dtStr = Datetime.newInstance(request.collectionDate.year(), request.collectionDate.month(), request.collectionDate.day()).format('yyyy-MM-dd');
                    
                    whereClause+= ' and Collection_Date__c = ' + dtStr;                 
              }
              if(String.isNotBlank(request.deliveryLocation))
                 whereClause+= ' and Delivery_Location__c =' + '\'' + request.deliveryLocation + '\' ';                  
            }   
            
            if(String.isNotBlank(operation) && operation.equalsIgnoreCase('Warehouse')){
                if(String.isNotBlank(request.warehouseStatus)) {               
    
                   String warehouseStatus =  request.warehouseStatus.replaceAll(';', '\',\'');               
                    whereClause+= ' and Warehouse_Status__c in (' + '\'' + warehouseStatus + '\' )'; 
              
              }            
              if(request.requestedUnpackPackDate!=null){
                    string dtStr = Datetime.newInstance(request.requestedUnpackPackDate.year(), request.requestedUnpackPackDate.month(), request.requestedUnpackPackDate.day()).format('yyyy-MM-dd');
                    
                    whereClause+= ' and Requested_unpack_pack_date__c = ' + dtStr;                 
              }   
              if(String.isNotBlank(request.warehouseLocation))
                 whereClause+= ' and Delivery_Location__c =' + '\'' + request.warehouseLocation + '\' ';               
            } 
                
            Results response = new Results();
			response.whereClause = whereClause;
            System.debug('Where clause is --> '+whereClause);
            responseWrapper.add(response);
        }
        

        
          System.debug('@ responseWrapper' + JSON.serialize(responseWrapper));
        return responseWrapper; 
    }
    
    public class Requests {
        
        @InvocableVariable(label='Requested Date' description='Requested Date' required=false)
        public Date requestedDate;       
        
		@InvocableVariable(label='Delivery Status' description='Delivery Status' required=false)
        public String deliveryStatus;  
        
                
		@InvocableVariable(label='Delivery Location' description='Delivery Status' required=false)
        public String deliveryLocation;  
        
        @InvocableVariable(label='Collection Date' description='Collection Date' required=false)
        public Date collectionDate;       
        
		@InvocableVariable(label='Collection Status' description='Collection Status' required=false)
        public String collectionStatus;   

        @InvocableVariable(label='Warehouse Location' description='Warehouse Location' required=false)
        public String warehouseLocation;
        
        @InvocableVariable(label='Requested Unpack/Pack Date' description='Requested Unpack/Pack Date' required=false)
        public Date requestedUnpackPackDate;       
        
		@InvocableVariable(label='Warehouse Status' description='Warehouse Status' required=false)
        public String warehouseStatus;   
        
		@InvocableVariable(label='operation' description='operation' required=false)
        public String operation;           
        
    }
    
    public class Results {
        @InvocableVariable(label='Where Clause')
        public String whereClause;
    }
}