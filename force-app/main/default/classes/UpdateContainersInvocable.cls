global with sharing class UpdateContainersInvocable {
    
    @InvocableMethod
    public static List <Results> updateContainers(List<Requests> requestList){

        String orderId = requestList[0].orderId;
        String containerId = requestList[0].containerId;
        ID jobID = System.enqueueJob(new UpdateContainersQueueable(orderId,containerId));
        
        //Create a Results object to hold the return values
        Results response = new Results();
        
        //Add the return values to the Results object
        response.successMessage = 'Successful';
        response.isSuccess = true;
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        responseWrapper.add(response);
        return responseWrapper; 
    }
    
    public class Requests {
        @InvocableVariable(label='Order Id' description='Please Enter Order Id' required=true)
        public String orderId;
        
        @InvocableVariable(label='Container Id' description='Please Enter Container Id' required=true)
        public String containerId;
        
    }
    
    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
        @InvocableVariable(label='Success Flag')
        public boolean isSuccess;
    }
}