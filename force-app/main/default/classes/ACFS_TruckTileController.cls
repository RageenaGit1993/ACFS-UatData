/*
* @description: controller for ACFS_TruckTile component.
*/
public with sharing class ACFS_TruckTileController {
    
    public static String LOCATION_TYPE_CUSTOMER = ACFS_Constants.LOCATION_TYPE_CUSTOMER; 
    
    /**
    * @description to provide container and container's route information
    * @param Id containerId
    * @return Wrapper
    */
    @AuraEnabled  
    public static Wrapper fetchAddresses(String containerId) {  
        Wrapper wrap = new Wrapper();
        String soql;
        if(!Test.isRunningTest()){
            soql = Label.ACFS_Containers_Details+' '+Label.ACFS_Containers_Detail_where_clause+' '+Label.TRUCK_CONTAINER_ID_CLAUSE;
        } else {            
            soql = Label.ACFS_Containers_Details;            
        }
        // containerId = 'a0Z2w000002cAhIEAU';
        soql.replace(':containerId', '\''+containerId+'\'');
        List<ACFS_Container__c> listOfContainers =  Database.query(soql);
        
        String calloutDeveloperName = 'X'+UserInfo.getOrganizationId();
        if(!listOfContainers.isEmpty()){
            ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService(calloutDeveloperName);    
            String requestBody = service.prepareRequest(listOfContainers);
            service.setRequestBody(requestBody);            
            HttpResponse response = service.sendRequest(); 
           // System.debug('response.getStatusCode(): '+response.getStatusCode());
            if(response.getStatusCode() == 200){
                String responseString = response.getBody();//MOCK_RESPONSE;                
                List<ACFS_HTTPCalloutService.RouteResponse> routeResponses = service.parseResponse(responseString);                        
                List < CompleteAddressWrapper > listAddrWrap = new List < CompleteAddressWrapper >();                                  
                boolean addDeliveryLocation = true;                
                processContainerLocations(wrap,listAddrWrap,listOfContainers,routeResponses);                
                processWayPoints(wrap,listAddrWrap,listOfContainers,responseString);                
                wrap.listOfContainers = listOfContainers; 
                wrap.containerSize = listOfContainers.size();
                wrap.listAddrWrap = listAddrWrap;                  
            }          
        }        
        return wrap;          
    }
    
    /**
    * @description to provide route way information
    * @param Wrapper wrap,List < CompleteAddressWrapper > listAddrWrap, List<ACFS_Container__c> containers, String json
    * @return none
    */
      public static void processWayPoints(Wrapper wrap,List < CompleteAddressWrapper > listAddrWrap, 
                                                 List<ACFS_Container__c> containers, String json){
                                                     
           for ( ACFS_Container__c container: containers) {  
               if(String.isNotBlank(json)){
                   try{
                       List<TruckLocationDTO> routeResponseList = TruckLocationDTO.parse(json);
                       if(!routeResponseList.isEmpty()){
                           ACFS_HTTPCalloutService.RouteResponse routeResponse = new ACFS_HTTPCalloutService.RouteResponse();
                           routeResponse.id = routeResponseList[0].id;	//CN001
                           routeResponse.acfsContainerKey = routeResponseList[0].acfsContainerKey;	//ISY00389798-002
                           routeResponse.customerContainerId = routeResponseList[0].customerContainerId;	//a0Z8v000000AIxUEAW
                           routeResponse.currentLocation = routeResponseList[0].currentLocation;	//Yard 1
                           routeResponse.currentGeoLocationLongitude = routeResponseList[0].currentGeoLocationLongitude;	//151.21177
                           routeResponse.currentGeoLocationLatitude = routeResponseList[0].currentGeoLocationLatitude;	//-33.9827
                           routeResponse.destGeoLocationLongitude = routeResponseList[0].destGeoLocationLongitude;	//149.215461
                           routeResponse.destGeoLocationLatitude = routeResponseList[0].destGeoLocationLatitude;	//-34.95253
                           routeResponse.estTimeOfArrival = routeResponseList[0].estTimeOfArrival;	//2022-02-27T20:55:16Z
                           routeResponse.estMinutesToArrival = routeResponseList[0].estMinutesToArrival;	//235
                           routeResponse.estDistanceInKm = routeResponseList[0].estDistanceInKm;	//259.223

                           List<ACFS_HTTPCalloutService.LineString> lsList = new List<ACFS_HTTPCalloutService.LineString>();
                           for(TruckLocationDTO.LineString step: routeResponseList[0].lineString){
                               ACFS_HTTPCalloutService.LineString ls = new ACFS_HTTPCalloutService.LineString();
                               ls.lat = step.lat;
                               ls.lng = step.lng;
                               lsList.add(ls);
                           }
                           routeResponse.lineStrings= lsList;
                            
                           if(routeResponse!=null){
                               List<ACFS_HTTPCalloutService.LineString> steps = routeResponse.lineStrings;
                              // System.debug('steps:'+steps);
                               if(steps!=null && !steps.isEmpty()){
                                 //  System.debug('steps size: '+steps.size());
                                  Integer startPointIndex= 0;
                                   
                                   for(Integer i=0 ; i < steps.size() ; i++){
                                       //j is end path's end point of ACFS_HTTPCalloutService.LineString
                                       Integer j = i+1;
                                       if(i==steps.size()-1){
                                           j = steps.size()-2;
                                       }
                                       CompleteAddressWrapper centeraddrWrap = new CompleteAddressWrapper();
                                       centeraddrWrap.paths = new List<Paths>();
                                       
                                       AddressWrapper addressWrap = new AddressWrapper();
                                       //start point route management
                                       if(startPointIndex == 0){
                                          // System.debug('inside start step size');
                                           Paths startPosition = new Paths();
                                           startPosition.lat = decimal.valueOf(routeResponseList[0].currentGeoLocationLatitude); 
                                           startPosition.lng = decimal.valueOf(routeResponseList[0].currentGeoLocationLongitude); 
                                           centeraddrWrap.paths.add(startPosition);
                                           
                                           addressWrap.Longitude =''+routeResponseList[0].currentGeoLocationLongitude;  
                                           addressWrap.Latitude = ''+routeResponseList[0].currentGeoLocationLatitude; 
                                           centeraddrWrap.location = addressWrap;  
                                           
                                           Paths endPosition = new Paths();
                                           endPosition.lat = steps[i].lat; 
                                           endPosition.lng = steps[i].lng; 
                                           centeraddrWrap.paths.add(endPosition);
                                           
                                           centeraddrWrap.type = 'Polygon';
                                           centeraddrWrap.strokeColor = '#0000FF';
                                           centeraddrWrap.strokeOpacity = 1;
                                           centeraddrWrap.strokeWeight = 4;
                                           centeraddrWrap.fillColor = 'blue';
                                           centeraddrWrap.fillOpacity = 1; 
                                           
                                           listAddrWrap.add(centeraddrWrap);
                                           startPointIndex++;
                                           i = -1;
                                       } else{
                                           Paths startPosition = new Paths();
                                           startPosition.lat = steps[i].lat; 
                                           startPosition.lng = steps[i].lng;
                                           centeraddrWrap.paths.add(startPosition);
                                           
                                           addressWrap.Longitude =''+steps[i].lng; 
                                           addressWrap.Latitude = ''+steps[i].lat; 
                                           centeraddrWrap.location = addressWrap;  
                                           
                                           Paths endPosition = new Paths();
                                           endPosition.lat = steps[j].lat; 
                                           endPosition.lng = steps[j].lng;
                                           centeraddrWrap.paths.add(endPosition);
                                           
                                           centeraddrWrap.type = 'Polygon';
                                           centeraddrWrap.strokeColor = '#0000FF';
                                           centeraddrWrap.strokeOpacity = 1;
                                           centeraddrWrap.strokeWeight = 4;
                                           centeraddrWrap.fillColor = 'blue';
                                           centeraddrWrap.fillOpacity = 1; 
                                           
                                           listAddrWrap.add(centeraddrWrap);                                       
                                       }
                                       
                                       
                                   }
                              		
									
                                   //Find first Element
                                  	ACFS_HTTPCalloutService.LineString stepFirst = steps.get(0);
                                   	system.debug('stepFirst:'+stepFirst);
                                    if(stepFirst!=null){

                                        if(container!=null){
                                            CompleteAddressWrapper centeraddrWrapStart = new CompleteAddressWrapper();
                                            centeraddrWrapStart.paths = new List<Paths>();
                                            AddressWrapper addressWrap = new AddressWrapper();

                                            Paths startPosition = new Paths();
                                            startPosition.lat = stepFirst.lat;
                                            startPosition.lng = stepFirst.lng;
                                            System.debug('startPosition step first:--'+startPosition);
                                            
                                            centeraddrWrapStart.paths.add(startPosition);

                                            addressWrap.Longitude =''+routeResponseList[0].destGeoLocationLongitude;
                                            addressWrap.Latitude = ''+routeResponseList[0].destGeoLocationLatitude;
                                            centeraddrWrapStart.location = addressWrap;  
                                        
                                            Paths endPosition = new Paths();
                                            endPosition.lat = stepFirst.lat;
                                            endPosition.lng = stepFirst.lng;
                                            System.debug('endPosition step first:--'+endPosition);
                                            centeraddrWrapStart.paths.add(endPosition);
											System.debug('centeraddrWrapStart step first:'+centeraddrWrapStart); 
                                                         
                                            centeraddrWrapStart.type = 'Polygon';
                                            centeraddrWrapStart.strokeColor = '#0000FF';
                                            centeraddrWrapStart.strokeOpacity = 1;
                                            centeraddrWrapStart.strokeWeight = 4;
                                            centeraddrWrapStart.fillColor = 'blue';
                                            centeraddrWrapStart.fillOpacity = 1;
                                              
                                            listAddrWrap.add(centeraddrWrapStart);
                                        }    
                                    }
                                    
                                    ACFS_HTTPCalloutService.LineString lastStep = steps.get(steps.size()-1);
                                   	system.debug('lastStep:'+lastStep);
                                    if(lastStep!=null){

                                        if(container.Delivery_Location__c!=null){
                                            CompleteAddressWrapper centeraddrWrapEnd = new CompleteAddressWrapper();
                                            centeraddrWrapEnd.paths = new List<Paths>();
                                            AddressWrapper addressWrap = new AddressWrapper();

                                            Paths startPosition = new Paths();
                                            startPosition.lat = lastStep.lat;
                                            startPosition.lng = lastStep.lng;
                                            System.debug('startPosition in last step:--'+startPosition);
                                            centeraddrWrapEnd.paths.add(startPosition);

                                            addressWrap.Longitude =''+lastStep.lng;
                                            addressWrap.Latitude = ''+lastStep.lat;
                                            centeraddrWrapEnd.location = addressWrap;  
                                        
                                            Paths endPosition = new Paths();
                                            endPosition.lng =decimal.valueOf(routeResponseList[0].destGeoLocationLongitude);
                                            endPosition.lat =decimal.valueOf(routeResponseList[0].destGeoLocationLatitude);
                                            System.debug('endPosition in last step:--'+endPosition);
                                            centeraddrWrapEnd.paths.add(endPosition);
                                       		System.debug('centeraddrWrapEnd in last step:--'+centeraddrWrapEnd);   
                                            
                                            centeraddrWrapEnd.type = 'Polygon';
                                            centeraddrWrapEnd.strokeColor = '#0000FF';
                                            centeraddrWrapEnd.strokeOpacity = 1;
                                            centeraddrWrapEnd.strokeWeight = 4;
                                            centeraddrWrapEnd.fillColor = 'blue';
                                            centeraddrWrapEnd.fillOpacity = 1; 
                                                
                                            listAddrWrap.add(centeraddrWrapEnd);

                                        }    
                                    }                           

                               }

                           }
                       }
                   }Catch(Exception exp){
                       System.debug('Exception '+exp);
                   }
               }
           
           }                                           
	
    }
    
    /**
    * @description to set Container Location
    * @param Map<id,ACFSAddressWrapper> containerLocationMap, List < CompleteAddressWrapper > listAddrWrap
    * @return none
    */
    public static void setContainerLocation(Map<id,ACFSAddressWrapper> containerLocationMap, List < CompleteAddressWrapper > listAddrWrap){
        setAddressInformation(listAddrWrap,containerLocationMap,new MapIconWrapper());       
    }
    
    /**
    * @description to set Delivery Location
    * @param Map<id,ACFSAddressWrapper> containerLocationMap, List < CompleteAddressWrapper > listAddrWrap
    * @return none
    */    
    public static void setDeliveryLocation(Map<id,ACFSAddressWrapper> deliveryLocationMap, List < CompleteAddressWrapper > listAddrWrap){
        
        String path = Label.ACFS_ICON_POINT_RED_WITHOUT_CIRCLE;
        MapIconWrapper icon = new MapIconWrapper();
        icon.path = path;
        icon.fillColor= '#51d632'; 
        
        setAddressInformation(listAddrWrap,deliveryLocationMap,icon);        
    }
    
    /**
    * @description to set Yard Location
    * @param Map<id,ACFSAddressWrapper> yardMap,List < CompleteAddressWrapper > listAddrWrap
    * @return none
    */ 
    public static void setYardLocation(Map<id,ACFSAddressWrapper> yardMap,List < CompleteAddressWrapper > listAddrWrap){
        
        String path = Label.ACFS_ICON_POINT_RED;
        MapIconWrapper icon = new MapIconWrapper();
        icon.path = path;
        icon.fillColor= '#a60001'; 
        
        setAddressInformation(listAddrWrap,yardMap,icon);
    }
    
    /**
    * @description to provide Container Locations
    * @param Wrapper wrap,List < CompleteAddressWrapper > listAddrWrap,List<ACFS_Container__c> containers, List<ACFS_HTTPCalloutService.RouteResponse> routeResponses
    * @return none
    */
    public static void processContainerLocations(Wrapper wrap,List < CompleteAddressWrapper > listAddrWrap,List<ACFS_Container__c> containers, List<ACFS_HTTPCalloutService.RouteResponse> routeResponses){
        Map<id,ACFSAddressWrapper> deliveryLocationMap = new Map<id,ACFSAddressWrapper>();
        Map<id,ACFSAddressWrapper> yardMap = new Map<id,ACFSAddressWrapper>();  
        Map<id,ACFSAddressWrapper> containersMap = new Map<id,ACFSAddressWrapper>();                                    
        for ( ACFS_Container__c container: containers) {  
            
            ACFSAddressWrapper acfsaddrWrap = new ACFSAddressWrapper();
            acfsaddrWrap.Latitude = ''+routeResponses[0].currentGeoLocationLatitude; 
            acfsaddrWrap.Longitude = ''+routeResponses[0].currentGeoLocationLongitude;
            acfsaddrWrap.title = container.Name + ' is on Truck\t\t' + container.TruckID__c + '\t\t\t\t-\t\tETA:\t\t'+routeResponses[0].estMinutesToArrival +'\t'+'mins';
            String formattedETA = formatETA(routeResponses[0].estTimeOfArrival);
            acfsaddrWrap.description = '<b>Truck ID</b> : \t'+ container.TruckID__c + 
                '<br>  <b>ETA</b> :\t' +formattedETA;
            acfsaddrWrap.icon = 'utility:truck';
            
            containersMap.put(container.Id, acfsaddrWrap);
            
            if(container.Delivery_Location__c!=null){
                ACFSAddressWrapper acfsaddrWrapDL = new ACFSAddressWrapper();
                acfsaddrWrapDL.Longitude = ''+ routeResponses[0].destGeoLocationLongitude;
                acfsaddrWrapDL.Latitude = ''+routeResponses[0].destGeoLocationLatitude;
                acfsaddrWrapDL.title = container.Delivery_Location__r.Name; // 'IKEA, Hollinsworth Road, Marsden Park NSW 2765, Australia';//
                acfsaddrWrapDL.description = 'Delivery Location';
                acfsaddrWrapDL.icon = 'standard:instore_locations';
                deliveryLocationMap.put(container.Delivery_Location__c, acfsaddrWrapDL);
            }
            
            if(container.Yard__c!=null){
                ACFSAddressWrapper acfsaddrWrapYD = new ACFSAddressWrapper();
                acfsaddrWrapYD.Longitude = ''+ container.Yard__r.Longitude__c;
                acfsaddrWrapYD.Latitude = ''+container.Yard__r.Latitude__c;
                acfsaddrWrapYD.title = container.Yard__r.Name;//'IKEA, Hollinsworth Road, Marsden Park NSW 2765, Australia';//
                acfsaddrWrapYD.description = 'ACFS Yard'; 
                acfsaddrWrapYD.icon = 'custom:custom61';
                yardMap.put(container.Yard__c, acfsaddrWrapYD);
            }
        }
        
        setContainerLocation(containersMap,listAddrWrap );
        wrap.listOfAddress = containersMap.values();
        
        setDeliveryLocation(deliveryLocationMap,listAddrWrap);
    }
    
    /**
    * @description to provide ETA format
    * @param String eta
    * @return String
    */
    public static String formatETA(String eta){
        String formattedETA = eta;
        
        try{
            if(String.isNotBlank(eta)){
                String [] dateTimeArray = eta.split('T');
                String [] timeArray = dateTimeArray[1].split(':');
                formattedETA = timeArray[0] +':'+timeArray[1];
            }           
        }catch(Exception exp){
            
        }
        
        return formattedETA;
    }
    
    /**
    * @description to Address Information
    * @param List < CompleteAddressWrapper > listAddrWrap,Map<id,ACFSAddressWrapper> addressWrappers,MapIconWrapper mapIcon
    * @return none
    */
    public static void setAddressInformation(List < CompleteAddressWrapper > listAddrWrap,Map<id,ACFSAddressWrapper> addressWrappers,MapIconWrapper mapIcon){
        for(ACFSAddressWrapper acfsaddressWrapper : addressWrappers.values()){
            
            CompleteAddressWrapper centeraddrWrap = new CompleteAddressWrapper();
            centeraddrWrap.title = acfsaddressWrapper.title;  
            centeraddrWrap.icon = acfsaddressWrapper.icon;
            centeraddrWrap.description = acfsaddressWrapper.description;
            
            AddressWrapper addressWrap = new AddressWrapper();
            addressWrap.Longitude = acfsaddressWrapper.Longitude;
            addressWrap.Latitude = acfsaddressWrapper.Latitude;
            centeraddrWrap.location = addressWrap;                                                
            
            centeraddrWrap.mapIcon = mapIcon;
            listAddrWrap.add(centeraddrWrap);             	
        }         
    }
    
    /**
    * @description Wrapper class for truck details
    */
    public class Wrapper {  
        @AuraEnabled  
        public Integer containerSize;          
        @AuraEnabled  
        public List < ACFS_Container__c > listOfContainers;  
        @AuraEnabled  
        public List < CompleteAddressWrapper > listAddrWrap;
        @AuraEnabled  
        public List < ACFSAddressWrapper > listOfAddress;        
        @AuraEnabled
        public CompleteAddressWrapper center;
        
    }  
    
    /**
    * @description Address Wrapper class
    */
    public class AddressWrapper {  
        
        @AuraEnabled   
        public String Latitude;  
        @AuraEnabled   
        public String Longitude;  
        
    }
    
    /**
    * @description Map's Icon Wrapper class
    */ 
    public class MapIconWrapper{
        @AuraEnabled   
        public String path = Label.ACFS_ICON_RED_TRUCK_PART1 + Label.ACFS_ICON_RED_TRUCK_PART2;
        @AuraEnabled   
        public String fillColor = '#ee2524'; 
        @AuraEnabled   
        public Decimal fillOpacity=1;  
        @AuraEnabled   
        public Decimal strokeWeight=0; 
        @AuraEnabled   
        public Decimal scale=.10;
        @AuraEnabled   
        public Anchor anchor= new Anchor();
        
    }
    
    /**
    * @description Complete Address Wrapper
    */
    public class CompleteAddressWrapper {  
        
        @AuraEnabled   
        public String title; 
        @AuraEnabled   
        public String description; 
        @AuraEnabled   
        public String icon;  
        @AuraEnabled   
        public AddressWrapper location;  
        @AuraEnabled   
        public MapIconWrapper mapIcon;
        @AuraEnabled 
        public String type;
        @AuraEnabled 
        public List<Paths> paths;
        @AuraEnabled 
        public String strokeColor;
        @AuraEnabled 
        public Integer strokeOpacity;
        @AuraEnabled 
        public Integer strokeWeight;
        @AuraEnabled 
        public String fillColor;
        @AuraEnabled 
        public Double fillOpacity;        
    }
    
    /**
    * @description ACFS Address Wrapper
    */
    public class ACFSAddressWrapper { 
        @AuraEnabled  
        public String title; 
        @AuraEnabled  
        public String description; 
        @AuraEnabled  
        public String Latitude;  
        @AuraEnabled  
        public String Longitude;
        @AuraEnabled  
        public String icon;
        
    }
    
    /**
    * @description Paths Wrapper
    */
    public class Paths {
        @AuraEnabled
        public Double lat;
        @AuraEnabled
        public Double lng;
    }
    
    /**
    * @description Anchor Wrapper
    */
    public class Anchor {
        @AuraEnabled
        public Double x = 46.5;
        @AuraEnabled
        public Double y = 75;
    }
    
}