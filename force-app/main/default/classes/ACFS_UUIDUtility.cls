global with sharing class ACFS_UUIDUtility {
    
    @InvocableMethod
    public static List<Result> getUUID(List<Request> requestList){
        
        System.debug('@ requestList' + JSON.serialize(requestList));
            
         
        //Wrap the Results object in a List container 
      
		List<Result> responseWrapper= new List<Result>();
        
        for(Request request: requestList){

                Result response = new Result();
                response.comtracRefId = ACFS_Utilities.getUUID(request.containerName);
                responseWrapper.add(response);   

        }

        return responseWrapper; 
    }
    
    public class Request {
        @InvocableVariable(label='Container Name' description='Please Enter Container Name')
        public String containerName;
       
    }
    
    public class Result {
        @InvocableVariable(label='Comtrac Ref Id')
        public String comtracRefId;
    }
}