public class ACFS_HTTPCalloutService {
    
    ACFS_HTTPCalloutConfiguration__mdt calloutMetadata;
    String endpointURL, requestMethod, requestBody;
    Integer requestTimeout;
    Map<String, String> headerParametersMap;
    static final String TYPE_HEADER_PARAMETERS = 'HEADER_PARAMETERS';
    HTTPRequest request;
    
     /*
    * Getters and Setters - Begin
    */
	public String getEndpointURL() {
		return endpointURL;
	}

	public void setEndpointURL(String endpointURL) {
		this.endpointURL = endpointURL;
	}

	public String getRequestMethod() {
		return requestMethod;
	}

	public void setRequestMethod(String requestMethod) {
		this.requestMethod = requestMethod;
	}

	public String getRequestBody() {
		return requestBody;
	}

	public void setRequestBody(String requestBody) {
		this.requestBody = requestBody;
	}

	public Integer getRequestTimeout() {
		return requestTimeout;
	}

	public void setRequestTimeout(Integer requestTimeout) {
		this.requestTimeout = requestTimeout;
	}

    public String getHeaderParameter(String key) {
        return headerParametersMap.get(key);
    }

    public Map<String, String> getHeaderParameters() {
        return headerParametersMap;
    }

    public void setHeaderParameter(String key, String value) {
        if(String.isNotEmpty(key) && String.isNotEmpty(value)) {
            headerParametersMap.put(key, value);
        }
    }

    public void removeHeaderParameter(String key) {
        headerParametersMap.remove(key);
    }


    /*
    * Getters and Setters - End
    */

    /*
    * Constructor
    */
    public ACFS_HTTPCalloutService() {
        initialize();
    }

    /*
    * Constructor with Custom Metadata
    */
    public ACFS_HTTPCalloutService(String customMetadataName) {
        try {
            calloutMetadata = [
                SELECT Method__c, HeaderParameters__c, Endpoint__c,
                Timeout__c FROM ACFS_HTTPCalloutConfiguration__mdt
                WHERE DeveloperName =:customMetadataName
            ];
            System.debug('@calloutMetadata'+JSON.serialize(calloutMetadata));
        } catch (Exception e) {
            
        }
        initialize();
    }

    /*
    * Initialization of class variables
    */
    private void initialize() {
        headerParametersMap = new Map<String, String>();
        if(calloutMetadata != null) {
            endpointURL = calloutMetadata.Endpoint__c;
            requestMethod = calloutMetadata.Method__c;
            requestTimeout = Integer.valueOf(calloutMetadata.Timeout__c);
            setUrlOrHeaderParameters(TYPE_HEADER_PARAMETERS, calloutMetadata.HeaderParameters__c);
        }
    }

    /*
    * This method is used to set URL or Header parameters from Custom Metadata
    */
    private void setUrlOrHeaderParameters(String parameterType, String parameterInfo) {
        if(String.isNotEmpty(parameterInfo)) {
            Map<String, String> parametersMap = new Map<String, String>();
            List<String> parameters = parameterInfo.split('\n');
            for(String urlParam : parameters) {
                List<String> keyValuePair = urlParam.trim().split(':');
                if(!keyValuePair.isEmpty()) {
                    if(keyValuePair.size() == 2) {
                        if(String.isNotEmpty(keyValuePair[0]) && String.isNotEmpty(keyValuePair[1])) {
                            parametersMap.put(keyValuePair[0], keyValuePair[1]);
                        }
                    } else if(
                        (keyValuePair.size() == 1) &&
                        (parameterType != TYPE_HEADER_PARAMETERS)
                    ) {
                        if(String.isNotEmpty(keyValuePair[0])) {
                            parametersMap.put(keyValuePair[0], '');
                        }
                    }
                }
            }
			if(parameterType == TYPE_HEADER_PARAMETERS) {
                headerParametersMap.putAll(parametersMap);
            }
        }
    }

    /*
    * This method is used to set Header parameters using headerParametersMap
    */
    private void addHeaderParameters() {
        for(String key : headerParametersMap.keySet()) {           
            request.setHeader(key, headerParametersMap.get(key));
        }
    }

    /*
    * This method is used to form HTTP Request
    */
    public void formHTTPRequest() {
        request = new HTTPRequest();
        addHeaderParameters();
        if(String.isNotEmpty(endpointURL)) {
            endpointURL = endpointURL.substringBefore('?');           
            request.setEndpoint(endpointURL);
        }
        if(String.isNotEmpty(requestMethod)) {
            request.setMethod(requestMethod);
        }
        if(requestTimeout!=null) {
            request.setTimeout(requestTimeout);
        }
        
         if(String.isNotEmpty(requestBody)) {
            request.setBody(requestBody);
        }
    }

    /*
    * This method forms and returns the HTTP Request without sending (for debugging purposes)
    */
    public HTTPRequest getRequest() {
        formHTTPRequest();
        return request;
    }

    /*
    * This method is used to send HTTP Request and return the response
    */
    public HTTPResponse sendRequest() {
        formHTTPRequest();
        Http http = new Http();
        return http.send(request);
    }

    /*
    * This method is used to send HTTP Request received in parameter and return the response
    */
    public HTTPResponse sendRequest(HTTPRequest request) {
        Http http = new Http();
        return http.send(request);
    }
    
	public class Route {
		public String id;	//CN001
		public String truckId;	//CA732
		public String acfsContainerKey;	//ISY00389798-002
		public String customerContainerId;	//a0Z8v000000AIxUEAW
		public String currentLocation;	//en route to destination
		public String destGeoLocationLongitude;	//149.215461
		public String destGeoLocationLatitude;	//-34.95253
		public String initialCall;	//2022-02-27T20:55:16Z
		public String initialETA;	//300
	}
    

	public class RouteResponse {
		public String id;	//CN001
		public String acfsContainerKey;	//ISY00389798-002
		public String customerContainerId;	//a0Z8v000000AIxUEAW
		public String currentLocation;	//Yard 1
		public String currentGeoLocationLongitude;	//151.21177
		public String currentGeoLocationLatitude;	//-33.9827
		public String destGeoLocationLongitude;	//149.215461
		public String destGeoLocationLatitude;	//-34.95253
		public String estTimeOfArrival;	//2022-02-27T20:55:16Z
		public String estMinutesToArrival;	//235
		public String estDistanceInKm;	//259.223
        public List<LineString> lineStrings;
	}

    public class LineString{
      public Double lat;
		public Double lng;  
    }

	public class StartPosition {
		public Double lat;
		public Double lng;
	}    
    
	public List<RouteResponse> parseResponse(String json){
        //System.debug('@response'+json);
		return (List<RouteResponse>) System.JSON.deserialize(json, List<RouteResponse>.class);
	}
    
 	public String parseRequest(List<Route> routes){
		return (String) System.JSON.serialize(routes,true);
	}   
    
    public String prepareRequest(List<ACFS_Container__c> containers){
		List<Route> routes = new List<Route>();
         
        if(!containers.isEmpty()){
            for(ACFS_Container__c container: containers){

                if((container.Delivery_Location__c != null) && (container.Delivery_Location__r.ACFS_Address__c != null)){
                	if((container.Delivery_Location__r.ACFS_Address__r.Location__Latitude__s != null) && (container.Delivery_Location__r.ACFS_Address__r.Location__Longitude__s != null)){

                        String initialCall = container.Initial_Truck_Location_Call__c != null ? ''+container.Initial_Truck_Location_Call__c : ''; 
                        String initialETA = container.Truck_ETA_Initial__c != null ? ''+container.Truck_ETA_Initial__c : ''; 

                    	Route route = new Route();
                		route.id = container.Name;//'MSDU8267550';
                		route.truckId = container.TruckID__c; // CA208 CA724
                		route.acfsContainerKey = container.Comtrac_Ref_Id__c; //'IBR00228529-006';//
                		route.customerContainerId = container.id; //'a0Z2w000002cAhIEAU';//
                		route.currentLocation = container.Container_Location__c;//'en route to destination';
                		route.destGeoLocationLatitude = container.Delivery_Location__r.ACFS_Address__r.Location__Latitude__s+''; //'-33.7186'+'';//
                		route.destGeoLocationLongitude = ''+ container.Delivery_Location__r.ACFS_Address__r.Location__Longitude__s; // ''+ '150.8431';//
                        route.initialCall = initialCall;
                        route.initialETA = initialETA;
						routes.add(route);
                        
                	}
                }
            }            
        }
        
        return routes.isEmpty()?null:parseRequest(routes);
        
	}
    
    public List<ACFS_Container__c> prepareResponse(List<RouteResponse> routeResponses){
   		 List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
        
        for ( RouteResponse routeResponse : routeResponses){
            System.debug('@@ routeResponse'+ routeResponse.id);
            boolean isContainerIdAvailable = !(String.isBlank(routeResponse.customerContainerId));
            boolean isestTimeOfArrivalAvailable = !(String.isBlank(routeResponse.estTimeOfArrival));
            
            if(isContainerIdAvailable && isestTimeOfArrivalAvailable){
                
                ACFS_Container__c container = new ACFS_Container__c();
             	container.Id = ID.valueOf(routeResponse.customerContainerId);
                if(String.isNotBlank(routeResponse.currentGeoLocationLatitude)){
                    container.Truck_Current_Geo_Location__Latitude__s = Double.valueOf(routeResponse.currentGeoLocationLatitude);
                }
                if(String.isNotBlank(routeResponse.currentGeoLocationLongitude)){
                    container.Truck_Current_Geo_Location__Longitude__s = Double.valueOf(routeResponse.currentGeoLocationLongitude);
                }
                if(String.isNotBlank(routeResponse.destGeoLocationLatitude)){
                    container.Truck_Destination_Geo_Location__Latitude__s = Double.valueOf(routeResponse.destGeoLocationLatitude);
                }
                if(String.isNotBlank(routeResponse.destGeoLocationLongitude)){
                    container.Truck_Destination_Geo_Location__Longitude__s = Double.valueOf(routeResponse.destGeoLocationLongitude);
                }
                container.Est_Time_Of_Truck_Arrival_DateTime_Text__c =  routeResponse.estTimeOfArrival;
                
                if(String.isNotBlank(routeResponse.estMinutesToArrival)){
                    container.Estimated_Minutes_To_Arrival__c = Double.valueOf(routeResponse.estMinutesToArrival);
                }
                if(String.isNotBlank(routeResponse.estDistanceInKm)){
                    container.Estimated_Distance_In_Kilometer__c = Double.valueOf(routeResponse.estDistanceInKm);
                }
                
                container.Truck_Current_Geo_Location_Last_Updated__c = System.now();
                containersToUpdate.add(container);
            }
        }
        return containersToUpdate;
    }

    // Map Changes by Beau
    public List<ACFS_Container__c> prepareResponse(List<TruckLocationDTO> routeResponses){
        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
    
        for ( TruckLocationDTO routeResponse : routeResponses){
            System.debug('@@ routeResponse Beau'+ routeResponse.id);
            boolean isContainerIdAvailable = !(String.isBlank(routeResponse.customerContainerId));
            boolean isestTimeOfArrivalAvailable = !(String.isBlank(routeResponse.estTimeOfArrival));
            
            if(isContainerIdAvailable && isestTimeOfArrivalAvailable){
                
                ACFS_Container__c container = new ACFS_Container__c();
                container.Id = ID.valueOf(routeResponse.customerContainerId);//'a0Z9n0000002BMSEA2';
                container.Est_Time_Of_Truck_Arrival_DateTime_Text__c =  routeResponse.estTimeOfArrival;
                
                if(String.isNotBlank(routeResponse.currentGeoLocationLatitude)){
                    container.Truck_Current_Geo_Location__Latitude__s = Double.valueOf(routeResponse.currentGeoLocationLatitude);
                }
                if(String.isNotBlank(routeResponse.currentGeoLocationLongitude)){
                    container.Truck_Current_Geo_Location__Longitude__s = Double.valueOf(routeResponse.currentGeoLocationLongitude);
                }
                
                if(String.isNotBlank(routeResponse.estMinutesToArrival)){
                    container.Estimated_Minutes_To_Arrival__c = Double.valueOf(routeResponse.estMinutesToArrival);
                }
                if(String.isNotBlank(routeResponse.estDistanceInKm)){
                    container.Estimated_Distance_In_Kilometer__c = Double.valueOf(routeResponse.estDistanceInKm);
                }
                
                if(String.isBlank(routeResponse.initialCall)){
                    container.Initial_Truck_Location_Call__c = System.NOW();
                }
                if(String.isBlank(routeResponse.initialETA)){
                    container.Truck_ETA_Initial__c = Double.valueOf(routeResponse.estMinutesToArrival);
                }

                container.Truck_Current_Geo_Location_Last_Updated__c = System.now();
                containersToUpdate.add(container);
            }
        }
    return containersToUpdate;      
    }
    
}