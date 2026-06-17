@RestResource(urlMapping='/service/report')
global with sharing class ACFS_ReportService {
    
    @HttpGet
    global static String doGet() {
        
        RestRequest req = RestContext.request;
        String reportId = req.params.get('reportId');
        String reference = '/'+ reportId+'?excel=1&isdtp=p1';
        ApexPages.PageReference rept = new ApexPages.PageReference(reference);
        return rept.getContent().toString();        
    }
    
}