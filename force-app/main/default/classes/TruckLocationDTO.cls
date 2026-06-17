/*
 * @description controller for ACFS_TruckTileController's response.
 */ 
public class TruckLocationDTO {

	public String id {get;set;} 
	public String acfsContainerKey {get;set;} 
	public String customerContainerId {get;set;} 
	public String currentLocation {get;set;} 
	public String currentGeoLocationLongitude {get;set;} 
	public String currentGeoLocationLatitude {get;set;} 
	public String destGeoLocationLongitude {get;set;} 
	public String destGeoLocationLatitude {get;set;} 
	public String estTimeOfArrival {get;set;} 
	public String estMinutesToArrival {get;set;} 
	public String estDistanceInKm {get;set;} 
	public List<LineString> lineString {get;set;} 
	public String initialCall {get;set;} 
	public String initialETA {get;set;} 

	public TruckLocationDTO(JSONParser parser) {
		while (parser.nextToken() != System.JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
					if (text == 'id') {
						id = parser.getText();
					} else if (text == 'acfsContainerKey') {
						acfsContainerKey = parser.getText();
					} else if (text == 'customerContainerId') {
						customerContainerId = parser.getText();
					} else if (text == 'currentLocation') {
						currentLocation = parser.getText();
					} else if (text == 'currentGeoLocationLongitude') {
						currentGeoLocationLongitude = parser.getText();
					} else if (text == 'currentGeoLocationLatitude') {
						currentGeoLocationLatitude = parser.getText();
					} else if (text == 'destGeoLocationLongitude') {
						destGeoLocationLongitude = parser.getText();
					} else if (text == 'destGeoLocationLatitude') {
						destGeoLocationLatitude = parser.getText();
					} else if (text == 'estTimeOfArrival') {
						estTimeOfArrival = parser.getText();
					} else if (text == 'estMinutesToArrival') {
						estMinutesToArrival = parser.getText();
					} else if (text == 'estDistanceInKm') {
						estDistanceInKm = parser.getText();
					} else if (text == 'initialCall') {
						initialCall = parser.getText();
					} else if (text == 'initialETA') {
						initialETA = parser.getText();
					} else if (text == 'lineString') {
						lineString = arrayOfLineString(parser);
					} else {
						System.debug(LoggingLevel.WARN, 'TruckLocationDTO consuming unrecognized property: '+text);
						consumeObject(parser);
					}
				}
			}
		}
	}
	
	public class LineString {
		public Double lat {get;set;} 
		public Double lng {get;set;} 

		public LineString(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'lat') {
							lat = parser.getDoubleValue();
						} else if (text == 'lng') {
							lng = parser.getDoubleValue();
						} else {
							System.debug(LoggingLevel.WARN, 'LineString consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	
	public static List<TruckLocationDTO> parse(String json) {
		System.JSONParser parser = System.JSON.createParser(json);
		return arrayOfTruckLocationDTO(parser);
	}
	
	public static void consumeObject(System.JSONParser parser) {
		Integer depth = 0;
		do {
			System.JSONToken curr = parser.getCurrentToken();
			if (curr == System.JSONToken.START_OBJECT || 
				curr == System.JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == System.JSONToken.END_OBJECT ||
				curr == System.JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}
	
    private static List<TruckLocationDTO> arrayOfTruckLocationDTO(System.JSONParser p) {
        List<TruckLocationDTO> res = new List<TruckLocationDTO>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new TruckLocationDTO(p));
        }
        return res;
    }

    private static List<LineString> arrayOfLineString(System.JSONParser p) {
        List<LineString> res = new List<LineString>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new LineString(p));
        }
        return res;
    }


}