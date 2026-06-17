@RestResource(urlMapping='/service/linkvs')
global with sharing class ACFS_LinkVesselScheduleRestService {
  
    @HttpGet
    global static String doGet() {
     
        RestRequest req = RestContext.request;
        String jobId = req.params.get('jobId');
	    return ACFS_LinkService.linkVSService(jobId);
    }
  
}