public with sharing class ACFS_TruckLocationController {
    
    public static String LOCATION_TYPE_CUSTOMER = ACFS_Constants.LOCATION_TYPE_CUSTOMER;    
    
    @AuraEnabled  
    public static Wrapper fetchAddresses(String location) {  
        
 
        List < ACFS_Container__c > listOfContainers = new List < ACFS_Container__c >(); 
        
        Wrapper wrap = new Wrapper();  
        boolean addDeliveryLocation = true;
        
        List<ACFS_Container__c> containers = new List<ACFS_Container__c>();
        //System.debug('location'+location);
        String query = Label.TRUCK_ADDRESS_QUERY + ' ' + Label.TRUCK_ADDRESS_WHERE_CLAUSE;
        query += String.isNotBlank(location)? ' ' +  Label.TRUCK_ADDRESS_DL_CLAUSE +' ' + Label.TRUCK_ADDRESS_ORDER_BY : ' ' + Label.TRUCK_ADDRESS_ORDER_BY;
        
        containers = Database.query(query);


        List<ACFSAddressWrapper> addressWrappers = new List<ACFSAddressWrapper>();

        for ( ACFS_Container__c container: containers) {
            ACFSAddressWrapper acfsaddrWrap = new ACFSAddressWrapper();
            acfsaddrWrap.Latitude = ''+container.Truck_Current_Geo_Location__Latitude__s;  
            acfsaddrWrap.Longitude = ''+ container.Truck_Current_Geo_Location__Longitude__s;
            acfsaddrWrap.title = container.Name + ' is on Truck\t\t' + container.TruckID__c + '\t\t\t\t-\t\tETA:\t\t'+container.Estimated_Minutes_To_Arrival__c +'\t'+'mins';
            String formattedETA = formatETATime(container.Est_Time_Of_Truck_Arrival_Date__c,container.Timezone__c);
            acfsaddrWrap.description = '<b>Truck ID </b>: \t'+ container.TruckID__c + 
                '<br> <b> ETA </b>:\t' +formattedETA; 
                //'<br>' + container.Estimated_Minutes_To_Arrival__c +'\t Minutes Away'; 
            acfsaddrWrap.icon = 'utility:truck';
            acfsaddrWrap.containerId = container.Id;
            addressWrappers.add(acfsaddrWrap);
        }
        
         
        
        wrap.listOfAddress = addressWrappers; 
        wrap.containerSize = listOfContainers.size();

        return wrap;  
        
    }
    
      public static String formatETATime(DateTime eta,String timeZone){
        String formattedETA = ''+eta;        
       
        try{
         if(eta!=null){
            timeZone = userinfo.getTimeZone().toString();                 
			formattedETA = eta.format('hh:mm a',timeZone);
        }           
        }catch(Exception exp){
            System.debug('Exception '+exp);
        }

        return formattedETA;
    }     
    
    /**
* @description : Locations are fetched from the containers visible to the user, filtered by state
* @author : TQDev | 30-03-2022
*
**/
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getLocations(){
        Map<String, String> options = new Map<String, String>();
        try {
            
                String query = Label.TRUCK_DL_QUERY 
                + ' ' + Label.TRUCK_ADDRESS_WHERE_CLAUSE 
                +  ' '+ Label.TRUCK_DL_GROUPBY_CLAUSE 
                + ' ' + Label.TRUCK_DL_ORDERBY_CLAUSE;
        
        
            AggregateResult[] deliveryLocations = Database.query(query);
            
            for(AggregateResult location : deliveryLocations){
                
                options.put(location.get('Id').toString(), location.get('Name').toString());
            }
            
            return options;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public class Wrapper {  
        @AuraEnabled  
        public Integer containerSize;          
        @AuraEnabled  
        public List < ACFSAddressWrapper > listOfAddress;     

        
    }  

    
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
        @AuraEnabled  
        public String containerId;
        
    }
   
}