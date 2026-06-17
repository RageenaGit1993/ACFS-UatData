/**
* @description       : Test class for ACFS_TruckLocationControllerTest
* @author            : TQDev
* @group             : 
* @last modified on  : 11-04-2022
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author   Modification
* 1.0   11-04-2022   TQDev   Initial Version
**/

@IsTest
private class ACFS_TruckLocationControllerTest {
     /*
    * Initializing constants
    */
    private static final String CUSTOM_METADATA_NAME = 'ACFS_Test_Metadata';
    private static final String ENDPOINT = 'https://www.acfstest.com';
    private static final String METHOD = 'POST';
    private static final String REQUEST_BODY ='['+
		'   {'+
		'      "id":"CN001",'+
		'      "truckId":"CA732",'+
		'      "acfsContainerKey":"ISY00389798-002",'+
		'      "customerContainerId":"a0Z8v000000AIxUEAW",'+
		'      "currentLocation":"en route to destination",'+
		'      "destGeoLocationLongitude":"149.215461",'+
		'      "destGeoLocationLatitude":"-34.95253"'+
		'   }'+
		']';//'{"acfsinput":"ACFS Test Input"}';
    private static final String REQUEST_BODY_XML = '<input>ACFS Test Input</input>';
    private static final String RESPONSE_BODY = '['+
		'    {'+
		'        "id": "CN001",'+
		'        "acfsContainerKey": "f3176f58-CN001-82320a02",'+
		'        "customerContainerId": "a0Z9D0000001HZZUA2",'+
		'        "currentLocation": "Port Botany",'+
		'        "currentGeoLocationLongitude": "151.22023",'+
		'        "currentGeoLocationLatitude": "-33.97667",'+
		'        "destGeoLocationLongitude": "149.215461",'+
		'        "destGeoLocationLatitude": "-33.975946",'+
		'        "estTimeOfArrival": "2022-02-28T10:30:10Z",'+
		'        "estMinutesToArrival": "270",'+
		'        "estDistanceInKm": "300.313"'+
		'    }'+
		']';//'{"acfsoutput":"ACFS Test Output"}';
    private static final Integer RESPONSE_SUCCESS = 200;
    private static final Integer TIMEOUT = 60000;
    private static final Boolean ISCOMPRESSED = true;
    private static final String KEY1 = 'acfskey1';
    private static final String KEY2 = 'acfskey2';
    private static final String VALUE1 = 'acfsvalue1';
    private static final String VALUE2 = 'acfsvalue2';
@testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        //Create Address 
        List<ACFS_Address__c> addresses =  ACFS_TestService.createACFSAddresses(1, 'QLD');
        
        ACFS_Address__c address = addresses.get(0);
        address.Location__Latitude__s = -33.975978361345845;
        address.Location__Longitude__s = 151.2150978130736;
        Database.update(address);
        
        List<ACFS_Location__c> deliveryLocations= ACFS_TestService.createACFSLocations(addresses,1,testAccs.get(0).Id);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);
        
        ACFS_Container__c container = testContainers.get(0);
       	container.Customer__c = testAccs.get(0).Id;
        container.Delivery_Location__c = deliveryLocations.get(0).Id;
        container.Job_Type__c = 'Import';
		container.Truck_Current_Geo_Location__Latitude__s = -33.938296090903584;
        container.Truck_Current_Geo_Location__Longitude__s = 151.18442049346504;  
        container.Estimated_Minutes_To_Arrival__c = 50;
        Database.update(container);
        

          

   }
    
    @isTest static void fetchAddressesTest(){
        List<ACFS_Container__c> containerList = [select id,Container_Event_Summary__c from ACFS_Container__c];
        System.debug('cesList'+containerList);   
        ACFS_Container_Event_Summary__c cvs = new ACFS_Container_Event_Summary__c(Id=containerList.get(0).Container_Event_Summary__c,
                                                                                  TruckID__c='AP227',Container_Location__c = 'en route to Delivery Location',
                                                                                  Truck_ETA_Calc_Reference__c=true); 
        
        
        cvs.Activity_Update_Latest__c = SYSTEM.today();    
        Database.update(cvs);
        
        ACFS_TruckLocationController.getLocations();
        Test.startTest();
        ACFS_TruckLocationController.fetchAddresses(null);
        Test.stopTest();
    }
}