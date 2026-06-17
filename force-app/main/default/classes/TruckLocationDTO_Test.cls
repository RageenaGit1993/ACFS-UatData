/*
 * @description test class for TruckLocationDTO.
 */ 
@IsTest
public class TruckLocationDTO_Test {
	
	// This test method should give 100% coverage
	static testMethod void testParse() {
		String json = '['+
		'    {'+
		'        \"id\": \"MSDU8267550\",'+
		'        \"acfsContainerKey\": \"IBR00228529-006\",'+
		'        \"customerContainerId\": \"a0Z2w000002cAhIEAU\",'+
		'        \"currentLocation\": \"Eastern Creek Yard\",'+
		'        \"currentGeoLocationLongitude\": \"150.85248\",'+
		'        \"currentGeoLocationLatitude\": \"-33.79492\",'+
		'        \"destGeoLocationLongitude\": \"150.8431\",'+
		'        \"destGeoLocationLatitude\": \"-33.7186\",'+
		'        \"estTimeOfArrival\": \"2023-03-13T20:28:08\",'+
		'        \"estMinutesToArrival\": \"10\",'+
		'        \"estDistanceInKm\": \"9.564\",'+
		'        \"lineString\": ['+
		'            {'+
		'                \"lat\": -33.795109,'+
		'                \"lng\": 150.853775'+
		'            },'+
		'            {'+
		'                \"lat\": -33.79467,'+
		'                \"lng\": 150.85387'+
		'            },'+
		'            {'+
		'                \"lat\": -33.79387,'+
		'                \"lng\": 150.85405'+
		'            }'+
		'        ]'+
		'    }'+
		']';
		List<TruckLocationDTO> r = TruckLocationDTO.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		TruckLocationDTO objTruckLocationDTO = new TruckLocationDTO(System.JSON.createParser(json));
		System.assert(objTruckLocationDTO != null);
		System.assert(objTruckLocationDTO.id == null);
		System.assert(objTruckLocationDTO.acfsContainerKey == null);
		System.assert(objTruckLocationDTO.customerContainerId == null);
		System.assert(objTruckLocationDTO.currentLocation == null);
		System.assert(objTruckLocationDTO.currentGeoLocationLongitude == null);
		System.assert(objTruckLocationDTO.currentGeoLocationLatitude == null);
		System.assert(objTruckLocationDTO.destGeoLocationLongitude == null);
		System.assert(objTruckLocationDTO.destGeoLocationLatitude == null);
		System.assert(objTruckLocationDTO.estTimeOfArrival == null);
		System.assert(objTruckLocationDTO.estMinutesToArrival == null);
		System.assert(objTruckLocationDTO.estDistanceInKm == null);
		System.assert(objTruckLocationDTO.lineString == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		TruckLocationDTO.LineString objLineString = new TruckLocationDTO.LineString(System.JSON.createParser(json));
		System.assert(objLineString != null);
		System.assert(objLineString.lat == null);
		System.assert(objLineString.lng == null);
	}
}