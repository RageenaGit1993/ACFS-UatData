@isTest
public class ACFS_HTTPCalloutServiceTest {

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


    /*
    * Testing with predefined custom metadata record
    */
    @isTest
    public static void testWithACFSCustomMetadata() {
        Test.startTest();
        ACFS_HTTPCalloutServiceMock testMock = new ACFS_HTTPCalloutServiceMock(RESPONSE_SUCCESS, RESPONSE_BODY);
        Test.setMock(HTTPCalloutMock.class, testMock);
        ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService(CUSTOM_METADATA_NAME);
        HTTPResponse testResponse = service.sendRequest();
        System.assertEquals(RESPONSE_SUCCESS, testResponse.getStatusCode());
        System.assertEquals(RESPONSE_BODY, testResponse.getBody());
        Test.stopTest();
    }

    /*
    * Testing with wrong custom metadata record to cover the custom exception scenario
    */
    @isTest
    public static void testWithWrongACFSCustomMetadata() {
        Test.startTest();
        try {
            ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService('TestMetadata1');
        } catch(Exception e) {
            
        }
        Test.stopTest();
    }
    
     /*
    * Testing without custom metadata
    */
    @isTest
    public static void testWithoutACFSCustomMetadata() {
        Test.startTest();
        ACFS_HTTPCalloutServiceMock testMock = new ACFS_HTTPCalloutServiceMock(RESPONSE_SUCCESS, RESPONSE_BODY);
        Test.setMock(HTTPCalloutMock.class, testMock);
        // Initializing service and testing all the getters and setters
        ACFS_HTTPCalloutService service = new ACFS_HTTPCalloutService();
        service.setEndpointURL(ENDPOINT);
        System.assertEquals(ENDPOINT, service.getEndpointURL());
        service.setRequestMethod(METHOD);
        System.assertEquals(METHOD, service.getRequestMethod());
        service.setRequestBody(REQUEST_BODY);
        System.assertEquals(REQUEST_BODY, service.getRequestBody());
        service.setRequestTimeout(TIMEOUT);
        System.assertEquals(TIMEOUT, service.getRequestTimeout());
        service.setHeaderParameter(KEY1, VALUE1);
        System.assertEquals(VALUE1, service.getHeaderParameter(KEY1));
        service.setHeaderParameter(KEY2, VALUE2);
        System.assertEquals(VALUE2, service.getHeaderParameter(KEY2));
        service.removeHeaderParameter(KEY2);
        System.assertEquals(null, service.getHeaderParameter(KEY2));
        Map<String, String> headerParams = service.getHeaderParameters();
        System.assertEquals(VALUE1, headerParams.get(KEY1));
        // Testing the request and response
        HTTPRequest testRequest = service.getRequest();
        System.assertEquals(METHOD, testRequest.getMethod());
        System.assertEquals(ENDPOINT, testRequest.getEndpoint());
        HTTPResponse testResponse = service.sendRequest();
        System.assertEquals(RESPONSE_SUCCESS, testResponse.getStatusCode());
        System.assertEquals(RESPONSE_BODY, testResponse.getBody());
        Test.stopTest();
    }
    
    @isTest
    static void prepareResponse(){
        Test.startTest();
        List<ACFS_HTTPCalloutService.RouteResponse> routeResponses = new List<ACFS_HTTPCalloutService.RouteResponse>();
        ACFS_HTTPCalloutService.RouteResponse routeResponse = new ACFS_HTTPCalloutService.RouteResponse();
        routeResponse.id = 'CN001';
        routeResponse.acfsContainerKey = 'ISY00389798-002';
        routeResponse.customerContainerId = 'a0Z8v000000AIxUEAW';
        routeResponse.currentLocation = 'Yard 1';
        routeResponse.currentGeoLocationLongitude = '151.21177';
        routeResponse.currentGeoLocationLatitude = '-33.9827';
        routeResponse.destGeoLocationLongitude = '149.215461';
        routeResponse.destGeoLocationLatitude = '-34.95253';
        routeResponse.estTimeOfArrival = '2022-02-27T20:55:16Z';
        routeResponse.estMinutesToArrival = '235';
        routeResponse.estDistanceInKm = '259.223';
        routeResponses.add(routeResponse);
        ACFS_HTTPCalloutService acfsHTTPCalloutService = new ACFS_HTTPCalloutService();
        acfsHTTPCalloutService.prepareResponse(routeResponses);
        Test.stopTest();
    }
    
        @isTest 
    static void ACFS_HTTPCalloutServiceTest() {
        Test.startTest();
        ACFS_HTTPCalloutServiceMock testMock = new ACFS_HTTPCalloutServiceMock(RESPONSE_SUCCESS, RESPONSE_BODY);
        Test.setMock(HTTPCalloutMock.class, testMock);
		ACFS_RouteDetailsScheduler.run(true);
        Test.stopTest();

    }
    
        @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainersImport = ACFS_TestService.createContainers(testOrders,2);
        
    }
 
}