global with sharing class ACFS_GetContainerList {
    
    @InvocableMethod
    public static List <Results> getWhereClause(List<Requests> requestList){
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        
        System.debug('requestList'+JSON.serialize(requestList));
        
        for(Requests request: requestList){
            String whereClause = ' CC_Status__c NOT IN (\'Closed\',\'Cancelled\') ';
            
            if(String.isNotBlank(request.portId))
                whereClause+= ' and Port__c =' + '\'' + request.portId + '\' ';  
            if(String.isNotBlank(request.wharfId))
                whereClause+= ' and Wharf__c =' + '\'' + request.wharfId + '\' ';  
            if(request.wharfRequiredDate!=null){                
                DateTime dt = request.wharfRequiredDate;               
                String formatedDt =  DateTime.newInstance( dt.year(), dt.month(), dt.day()).format('yyyy-MM-dd');               
                whereClause+= ' and Wharf_Req_Date__c =' + ' ' + formatedDt + ' ';  
            }
                
            if(String.isNotBlank(request.vbsPlanningStatus))
                whereClause+= ' and VBS_Status__c =' + '\'' + request.vbsPlanningStatus + '\' ';  
            if(String.isNotBlank(request.vbsPlanningReference))
                whereClause+= ' and VBS_Ref__c like ' + '\'%' + request.vbsPlanningReference + '%\' ';  
            
            
            Results response = new Results();
            response.whereClause = whereClause;
            responseWrapper.add(response);
        }
        
        
        
        System.debug('@ responseWrapper' + JSON.serialize(responseWrapper));
        return responseWrapper; 
    }
    
    public class Requests {
        @InvocableVariable(label='Port Id' description='Port Id' required=false)
        public String portId;  
        
        @InvocableVariable(label='Wharf Id' description='Wharf Id' required=false)
        public String wharfId;  
        
        @InvocableVariable(label='Wharf Required Date' description='Wharf Required Date' required=false)
        public Date wharfRequiredDate;       

        @InvocableVariable(label='VBS Planning Status' description='VBS Planning Status' required=false)
        public String vbsPlanningStatus;          
        
        @InvocableVariable(label='VBS Planning Reference' description='VBS Planning Reference' required=false)
        public String vbsPlanningReference;         
    }
    
    public class Results {
        @InvocableVariable(label='Where Clause')
        public String whereClause;
    }
}