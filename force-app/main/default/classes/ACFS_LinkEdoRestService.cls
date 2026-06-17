@RestResource(urlMapping='/service/linkedo')
global with sharing class ACFS_LinkEdoRestService {
    
    @HttpGet
    global static String doGet() {
        
        RestRequest req = RestContext.request;
        String jobId = req.params.get('jobId');
        return ACFS_LinkService.linkEDOService(jobId);
    }
    
}