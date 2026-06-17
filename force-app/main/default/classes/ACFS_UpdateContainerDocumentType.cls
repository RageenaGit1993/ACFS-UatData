global with sharing class ACFS_UpdateContainerDocumentType {
    public static final String APPLICABLE_TO_ORDER = 'Order';
    public static final String APPLICABLE_TO_CONTAINER = 'Container';
    @InvocableMethod
    public static List <Results> updateContainers(List<Requests> requestList){
        
        String fieldAPI = requestList[0].fieldAPI;
        String containerId = requestList[0].containerId;
        String applicableTo = requestList[0].applicableTo;
        String orderId = requestList[0].orderId;
        //AP-1964
        String holdStatus = requestList[0].holdStatus;
        System.debug('@ holdStatus ' + holdStatus);
        //Create a Results object to hold the return values
        Results response = new Results();
        //Add the return values to the Results object
        response.successMessage = 'Successful';
        response.isSuccess = true;
        
        try{        
            if(applicableTo == APPLICABLE_TO_CONTAINER){
                String soql  = 'SELECT Id ,'+fieldAPI+' FROM ACFS_Container__c where id=:containerId';
                System.debug('@ query' + soql);
                
                //Get Container to copy from
                List<ACFS_Container__c> containersFromList = Database.query(soql);
                
                //If List is not empty
                if(!containersFromList.isEmpty()){
                    sObject copyFromContainer = containersFromList.get(0);
                    copyFromContainer.put(fieldAPI, true);
                    copyFromContainer.put('Container_Hold_Status__c', holdStatus);
                    copyFromContainer.put('Release_Remarks__c', '');
                    copyFromContainer.put('Release_Date__c', null);
                    Database.update(copyFromContainer, false);
                }
            }
            
            else if(applicableTo == APPLICABLE_TO_ORDER){
                String soql2  = 'SELECT Id ,'+fieldAPI+' FROM ACFS_Container__c where order__c=:orderId';
                System.debug('@ query' + soql2);
                List<ACFS_Container__c> containersofOrder = Database.query(soql2);
                List<ACFS_Container__c> containerstoUpdate = new List<ACFS_Container__c>();
                //If List is not empty
                if(!containersofOrder.isEmpty()){
                    for(ACFS_Container__c container: containersofOrder){
                        container.put(fieldAPI, true);
                        container.put('Container_Hold_Status__c', holdStatus);
                        container.put('Release_Remarks__c', '');
                        container.put('Release_Date__c', null);
                        containerstoUpdate.add(container);
                    }                    
                    
                    if(containerstoUpdate.size() > 0){
                        List<Database.SaveResult> updateResults = Database.update(containerstoUpdate, false);
                        for (Database.SaveResult r : updateResults)
                        {
                            if (!r.isSuccess())
                            {
                                for (Database.Error e : r.getErrors())
                                { 
                                    Exception errorMsg = UTIL_Logging.createMappingException(e.getMessage());
                                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(errorMsg,'ACFS_UpdateContainerDocumentType', 'updateContainers' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                                    UTIL_Logging.logException(exLog);  
                                    response.successMessage = 'Failed';
                                    response.isSuccess = false;
                                }
                            }
                        }
                    }
                }
                
            }
            
        }Catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_UpdateContainerDocumentType', 'updateContainers' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);  
            response.successMessage = 'Failed';
            response.isSuccess = false;
        }
        
        
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        responseWrapper.add(response);
        return responseWrapper; 
    }
    
    public class Requests {
        @InvocableVariable(label='Field API Id' description='Please Field API Id' required=true)
        public String fieldAPI;
        
        @InvocableVariable(label='Container Id' description='Please Enter Container Id' required=true)
        public String containerId;
        
        @InvocableVariable(label='Order Id' description='Please Enter Order Id' required=true)
        public String orderId;
        
        @InvocableVariable(label='Applicable To' description='Please Enter Applicability' required=true)
        public String applicableTo;
        
        @InvocableVariable(label='Container Hold Status' description='Please Enter Container Hold Status')
        public String holdStatus;
        
    }
    
    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
        @InvocableVariable(label='Success Flag')
        public boolean isSuccess;
    }
}