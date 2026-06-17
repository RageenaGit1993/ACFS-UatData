@IsTest
private class ACFS_TruckTileControllerTest {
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
		'        "estDistanceInKm": "300.313",'+
        '        "lineString": ['+
        '            {'+
        '                 "lat": -33.956444,'+
         '                "lng": 151.199115'+
         '           },'+
        '            {'+
        '                "lat": -33.95662,'+
        '                "lng": 151.19944'+
        '            },'+
        '            {'+
        '                "lat": -33.9567,'+
        '                "lng": 151.19959'+
        '            },'+
        '            {'+
        '                "lat": -33.95674,'+
        '                "lng": 151.19969'+
        '            }'+
        '        ]'+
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
        Database.update(container);
        

          

   }
    
   
    @isTest static void fetchContainerAddressTest(){
       List<ACFS_Container__c> container =[ SELECT id FROM ACFS_Container__c ];
        System.assert(container.size()>0);
        Test.startTest();
        ACFS_HTTPCalloutServiceMock testMock = new ACFS_HTTPCalloutServiceMock(RESPONSE_SUCCESS, RESPONSE_BODY);
        Test.setMock(HTTPCalloutMock.class, testMock);
        ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService(CUSTOM_METADATA_NAME);
        HTTPResponse testResponse = service.sendRequest();
        System.assertEquals(RESPONSE_SUCCESS, testResponse.getStatusCode());
        System.assertEquals(RESPONSE_BODY, testResponse.getBody());
        ACFS_TruckTileController.fetchAddresses(container[0].Id);
        Test.stopTest();
    }    
    

}