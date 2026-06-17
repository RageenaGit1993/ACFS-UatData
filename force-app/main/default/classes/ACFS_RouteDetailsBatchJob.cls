global class ACFS_RouteDetailsBatchJob implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{
    
    public String whereClause = '';
    public String metadataDeveloperName;  
    
    public ACFS_RouteDetailsBatchJob(String metadataDeveloperName){        
        this.whereClause =Label.ACFS_EN_ROUTE;  
        this.metadataDeveloperName = metadataDeveloperName;
    }
    
    //start
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        String soql = 'select id, Name, TruckID__c, Comtrac_Ref_Id__c, Container_Location__c, Delivery_Location__r.ACFS_Address__r.Location__Longitude__s, Delivery_Location__r.ACFS_Address__r.Location__Latitude__s, Initial_Truck_Location_Call__c, Truck_ETA_Initial__c from ACFS_Container__c';        
         
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }  
        
        //System.debug('@ACFS_RouteDetailsBatchJob soql124: '+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    
    //execute
    global void execute(Database.BatchableContext BC, List<ACFS_Container__c> scope){
           // System.debug('scope size564: '+scope.size());
       
        try{
           // System.debug('scope size: '+scope.size());
            if(!scope.isEmpty()){
                String calloutDeveloperName = this.metadataDeveloperName;
                ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService(calloutDeveloperName);    
                
                String requestBody = service.prepareRequest(scope);
                service.setRequestBody(requestBody);
                
                HttpResponse response = service.sendRequest(); 
                if(response.getStatusCode() == 200){
                    String responseString = response.getBody();   
                    //List<ACFS_HTTPCalloutService.RouteResponse> routeResponses = new List<ACFS_HTTPCalloutService.RouteResponse>();//service.parseResponse(responseString);
                    if(String.isNotBlank(responseString)){
                        List<TruckLocationDTO> routeResponseList = TruckLocationDTO.parse(responseString);
                        if(!routeResponseList.isEmpty()){
                            List<ACFS_Container__c> containersToUpdate = service.prepareResponse(routeResponseList);
                            if(!containersToUpdate.isEmpty()){
                                update containersToUpdate;           		
                            } 
                        }                                       
                    }     
                } else{
                    System.debug('response.getStatusCode: '+response.getStatusCode());
                }               
            }        	
        } catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_RouteDetailsBatchJob' , 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog);
        }
    }
    
    //finish
    global void finish(Database.BatchableContext BC){
    }
}