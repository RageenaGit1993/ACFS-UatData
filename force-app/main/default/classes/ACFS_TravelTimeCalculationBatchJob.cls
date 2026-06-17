global class ACFS_TravelTimeCalculationBatchJob implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{

    public String whereClause = '';
    public String metadataDeveloperName;

    public ACFS_TravelTimeCalculationBatchJob(String metadataDeveloperName){        
        this.whereClause =Label.ACFS_TIME_TRAVEL;  
        this.metadataDeveloperName = metadataDeveloperName;
    }

    //start
    global Database.QueryLocator start(Database.BatchableContext BC){

        /*  */

        String soql = 'select id, Name, Comtrac_Ref_Id__c, ACFS_Current_Yard__r.ACFS_Address__r.Location__Longitude__s,ACFS_Current_Yard__r.ACFS_Address__r.Location__Latitude__s, Delivery_Location__r.ACFS_Address__r.Location__Longitude__s, Delivery_Location__r.ACFS_Address__r.Location__Latitude__s,Required_Date_Time_System__c, Initial_Live_Travel_Time_Estimate_Call__c from ACFS_Container__c';        
        
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }  

        System.debug('@ACFS_TravelTimeCalculationBatchJob soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }

     //execute
     global void execute(Database.BatchableContext BC, List<ACFS_Container__c> containersList){

        List<ACFS_Container__c> containers = new List<ACFS_Container__c>();
        System.debug( '*** containers *** --> '+containersList.size());

        if(!containersList.isEmpty()){
            for(ACFS_Container__c container: containersList){

                DateTime reqDT = container.Required_Date_Time_System__c;

                System.debug( '*** container Id *** --> '+container.Id);
                System.debug( '*** Required_Date_Time_System__c *** --> '+reqDT);

                Datetime now = Datetime.now();
                Integer offset = UserInfo.getTimezone().getOffset(now);
                Datetime DTLocal = now.addSeconds(offset/1000);

                DateTime twoHrBefore = Datetime.newInstanceGMT(reqDT.year(),reqDT.month() ,reqDT.day(),reqDT.hour()-2,reqDT.minute(),0);
                DateTime twoHrAfter = Datetime.newInstanceGMT(reqDT.year(),reqDT.month() ,reqDT.day(),reqDT.hour()+2,reqDT.minute(),0);

                System.debug( '*** DTLocal *** --> '+DTLocal);

                System.debug( '*** twoHrBefore *** --> '+twoHrBefore);
                System.debug( '*** twoHrBefore <=DTLocal *** --> '+ (twoHrBefore <= DTLocal));

                System.debug( '*** twoHrAfter *** --> '+twoHrAfter);
                System.debug( '*** DTLocal <= twoHrAfter *** --> '+ (DTLocal <= twoHrAfter));
                
                if(twoHrBefore <= DTLocal && DTLocal <= twoHrAfter){
                    System.debug( '*** container added *** --> '+container);
                    containers.add(container);
                }
            }
        }

        System.debug( '*** containers *** --> '+containers);

        if(containers.size() > 0){
            try{         
                String calloutDeveloperName = this.metadataDeveloperName;

                System.debug( '*** calloutDeveloperName *** --> '+calloutDeveloperName);
                ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService(calloutDeveloperName); 

                String requestBody = prepareRequest(containers);
                System.debug( '*** requestBody *** --> '+requestBody);

                if(requestBody != null){
                    service.setRequestBody(requestBody);

                    HttpResponse response = service.sendRequest();        
                    String responseString = response.getBody();      
                
                    System.debug( '*** responseString *** --> '+responseString);
    
                    List<TravelTimeResponse> travelTimeResponse = parseResponse(responseString);        
                    List<ACFS_Container__c> containersToUpdate = prepareResponse(travelTimeResponse);
                
                    System.debug('@ containersToUpdate'+ JSON.serialize(containersToUpdate));
                    if(!containersToUpdate.isEmpty()){
                        List<Database.SaveResult> saveResults =  Database.update(containersToUpdate, false);
                        System.debug('@ containersToUpdate'+ JSON.serialize(saveResults));
                    }
                }                

            } catch(Exception ex){
                System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_TravelTimeCalculationBatchJob' , 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                UTIL_Logging.logException(exLog);
            }
        }

        

     }
    
     //finish
     global void finish(Database.BatchableContext BC){
     }

     public class TravelTimeRequest {
        public String id;	//CN001
        public String acfsContainerKey;	//ISY00389798-002
        public String customerContainerId;	//a0Z8v000000AIxUEAW
        public String currentYardGeoLocationLongitude;	//145.1915439
        public String currentYardGeoLocationLatitude;	//-38.014301
        public String destGeoLocationLongitude;	//149.215461
        public String destGeoLocationLatitude;	//-34.95253
        public String initialCall;	//2022-02-27T20:55:16Z
    }

    public class TravelTimeResponse {
        public String id;	//CN001
        public String acfsContainerKey;	//ISY00389798-002
        public String customerContainerId;	//a0Z8v000000AIxUEAW
        public String currentGeoLocationLongitude;	//151.21177
        public String currentGeoLocationLatitude;	//-33.9827
        public String destGeoLocationLongitude;	//149.215461
        public String destGeoLocationLatitude;	//-34.95253
        public String estTimeOfArrival;	//2022-02-27T20:55:16Z
        public String estMinutesToArrival;	//235
        public String estDistanceInKm;	//259.223
        public String initialCall;	//2022-02-27T20:55:16Z
    }

    public String parseRequest(List<TravelTimeRequest> requests){
		return (String) System.JSON.serialize(requests,true);
	}   
    
    public String prepareRequest(List<ACFS_Container__c> containers){
		List<TravelTimeRequest> requests = new List<TravelTimeRequest>();
        
        if(!containers.isEmpty()){
            for(ACFS_Container__c container: containers){

                boolean deliveryLocation = (container.Delivery_Location__c != null && container.Delivery_Location__r.ACFS_Address__c != null);
                boolean currentYard =  (container.ACFS_Current_Yard__c != null && container.ACFS_Current_Yard__r.ACFS_Address__c != null);
                boolean deliveryGeoLocation = (container.Delivery_Location__r.ACFS_Address__r.Location__Latitude__s != null && container.Delivery_Location__r.ACFS_Address__r.Location__Longitude__s != null);
                boolean currentYardGeoLocation =  (container.ACFS_Current_Yard__r.ACFS_Address__r.Location__Latitude__s != null && container.ACFS_Current_Yard__r.ACFS_Address__r.Location__Longitude__s != null);

                String initialCall = container.Initial_Live_Travel_Time_Estimate_Call__c != null ? ''+container.Initial_Live_Travel_Time_Estimate_Call__c : ''; 

                System.debug( '*** deliveryLocation *** --> '+deliveryLocation);
                System.debug( '*** currentYard *** --> '+currentYard);
                System.debug( '*** deliveryGeoLocation *** --> '+deliveryGeoLocation);
                System.debug( '*** currentYardGeoLocation *** --> '+currentYardGeoLocation);

                if(deliveryLocation && currentYard){
                	if(deliveryGeoLocation && currentYardGeoLocation){
                    	TravelTimeRequest request = new TravelTimeRequest();
                		request.id = container.Name;
                		request.acfsContainerKey = container.Comtrac_Ref_Id__c;
                		request.customerContainerId = container.id;
                        request.currentYardGeoLocationLongitude = ''+container.ACFS_Current_Yard__r.ACFS_Address__r.Location__Longitude__s;
                		request.currentYardGeoLocationLatitude = ''+container.ACFS_Current_Yard__r.ACFS_Address__r.Location__Latitude__s;
                		request.destGeoLocationLatitude = ''+container.Delivery_Location__r.ACFS_Address__r.Location__Latitude__s;
                		request.destGeoLocationLongitude = ''+ container.Delivery_Location__r.ACFS_Address__r.Location__Longitude__s;
                		request.initialCall = initialCall;
						requests.add(request);
                        System.debug( '*** request *** --> '+request);
                	}
                }
            }            
        }
        
        return requests.isEmpty()?null:parseRequest(requests);
        
	}

    public List<TravelTimeResponse> parseResponse(String json){
        System.debug('@response'+json);
		return (List<TravelTimeResponse>) System.JSON.deserialize(json, List<TravelTimeResponse>.class);
	}

    public List<ACFS_Container__c> prepareResponse(List<TravelTimeResponse> travelTimeResponses){
        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
    
        for ( TravelTimeResponse travelTimeResponse : travelTimeResponses){

            System.debug('@@ delayResponse'+ travelTimeResponse.id);
            boolean isContainerIdAvailable = !(String.isBlank(travelTimeResponse.customerContainerId));
            boolean isestMinutesToArrivalAvailable = !(String.isBlank(travelTimeResponse.estMinutesToArrival));
            
            if(isContainerIdAvailable && isestMinutesToArrivalAvailable){
                
                ACFS_Container__c container = new ACFS_Container__c();

                container.Id = ID.valueOf(travelTimeResponse.customerContainerId);

                if(String.isNotBlank(travelTimeResponse.estMinutesToArrival)){
                    container.Live_Travel_Time__c = Double.valueOf(travelTimeResponse.estMinutesToArrival);
                }

                if(String.isBlank(travelTimeResponse.initialCall)){
                    container.Initial_Live_Travel_Time_Estimate_Call__c = System.NOW();
                }

                container.Latest_Live_Travel_Time_Estimate_Call__c = System.NOW();
                
                containersToUpdate.add(container);
            }
        }
      return containersToUpdate;

    }
}