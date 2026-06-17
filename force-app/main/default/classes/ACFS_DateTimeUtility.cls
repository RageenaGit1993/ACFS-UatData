global with sharing class ACFS_DateTimeUtility {
    
    @InvocableMethod
    public static List<Result> methods(List<Request> requestList){
        
        System.debug('@ requestList' + JSON.serialize(requestList));
            
         
        //Wrap the Results object in a List container 
      
		List<Result> responseWrapper= new List<Result>();
        
        for(Request request: requestList){
            
			String methodName = request.methodName;
            
            if(String.isNotBlank(methodName) && methodName.equalsIgnoreCase('DateTime.formatGMT')){
                DateTime myDateTime = Datetime.now();
                String formatted = myDateTime.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss.SSSZ');			
                Result response = new Result();
                response.result = formatted;
                responseWrapper.add(response);    
            }
   

        }

        return responseWrapper; 
    }
    
    public class Request {
        @InvocableVariable(label='Method Name' description='Please Requet Method Name')
        public String methodName;
       
    }
    
    public class Result {
        @InvocableVariable(label='Result')
        public String result;
    }
}