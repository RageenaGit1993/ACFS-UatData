@isTest
public class ACFS_TravelTimeCalculationBatchJobTest {
    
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
//private static final String REQUEST_BODY_XML = '<input>ACFS Test Input</input>';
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

    @isTest 
    static void ACFS_TravelTimeCalculationTest() {
        Test.startTest();
        ACFS_HTTPCalloutServiceMock testMock = new ACFS_HTTPCalloutServiceMock(RESPONSE_SUCCESS, RESPONSE_BODY);
        Test.setMock(HTTPCalloutMock.class, testMock);
		ACFS_TravelTimeCalculationScheduler.run(true);
        Test.stopTest();

    }
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        //Create Delivery Address 
        List<ACFS_Address__c> deladdresses =  ACFS_TestService.createACFSAddresses(1, 'NSW');
        
        ACFS_Address__c address = deladdresses.get(0);
        address.Location__Latitude__s = -38.014301;
        address.Location__Longitude__s = 145.1915439;
        Database.update(address);
        
        List<ACFS_Location__c> deliveryLocations= ACFS_TestService.createACFSLocations(deladdresses,1,testAccs.get(0).Id);

         //Create Yard
         List<ACFS_Address__c> yardaddresses =  ACFS_TestService.createACFSAddresses(1, 'NSW');
        
         ACFS_Address__c ydAddress = yardaddresses.get(0);
         ydAddress.Location__Latitude__s = -33.78782;
         ydAddress.Location__Longitude__s = 145.1915439;
         Database.update(ydAddress);

         List<ACFS_Location__c> currentYards= ACFS_TestService.createACFSLocations(yardaddresses,1,testAccs.get(0).Id);
         ACFS_Location__c currentYard = currentYards[0];
         currentYard.Location_Type__c = 'Yard';
         Database.update(currentYard);

        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);

        ACFS_Container__c container = testContainers[0];

        container.ACFS_Current_Yard__c = currentYards[0].Id;
        container.Delivery_Location__c = deliveryLocations.get(0).Id;
        container.Required_Date_Time_GMT_Date__c = System.TODAY();
        container.Required_Date_Time_System__c = System.now();
        container.Required_Date_Time_GMT_Text__c = string.valueOfGmt(System.now());
        update container;
        
    }
}