@isTest
public class ACFS_HTTPCalloutServiceMock implements HTTPCalloutMock {

    private HTTPResponse response;
    private Integer responseCode;
    private String responseBody;
    private String responseStatus;

    private Map<String, String> responseHeaders;

    /*
    * Constructor
    */
    public ACFS_HTTPCalloutServiceMock() {
        responseHeaders = new Map<String, String>();
    }

    /*
    * Constructor with response code and response body
    */
    public ACFS_HTTPCalloutServiceMock(Integer responseCode, String responseBody) {
        responseHeaders = new Map<String, String>();
        this.responseCode = responseCode;
        this.responseBody = responseBody;
    }

    /*
    * Getters and Setters - Begin
    */
	public Integer getResponseCode() {
		return responseCode;
	}

	public void setResponseCode(Integer responseCode) {
		this.responseCode = responseCode;
	}

	public String getResponseBody() {
		return responseBody;
	}

	public void setResponseBody(String responseBody) {
		this.responseBody = responseBody;
	}

    public Map<String, String> getResponseHeaders() {
        return responseHeaders;
    }

    public void setResponseHeader(String key, String value) {
        responseHeaders.put(key, value);
    }

	public String getResponseStatus() {
		return responseStatus;
	}

	public void setResponseStatus(String responseStatus) {
		this.responseStatus = responseStatus;
	}

    /*
    * Getters and Setters - End
    */

    /*
    * This method is used to generate and send the mock HTTP Response for the incoming request
    */
    public HTTPResponse respond(HTTPRequest request) {
        response = new HTTPResponse();
        if(responseCode!=null) {
            response.setStatusCode(responseCode);
        }
        if(responseStatus!=null) {
            response.setStatus(responseStatus);
        }

        response.setBody(responseBody);
        if(responseHeaders != null) {
            for(String headerKey : responseHeaders.keySet()) {
                response.setHeader(headerKey, responseHeaders.get(headerKey));
            }
        }
        return response;
    }
}