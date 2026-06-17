global with sharing class ACFS_GETDocumentsList {
    
    @InvocableMethod
    public static List <Results> getDocumentList(List<Requests> requestList){
        
        
        
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        
        
        for(Requests request: requestList){       
            
            String containerId = request.containerId;
            
            //Add the return values to the Results object
            responseWrapper.add(getListOfDocuments(containerId));
            
        }
        return responseWrapper; 
    }
    
    public  static Results getListOfDocuments( String containerId ){
        List<String> documentsTobeUploaded = new List<String>();
        List<String> documentsTobeUploadedValues = new List<String>();
        
        try{
            
            List<ACFS_Document__mdt> documents = [select  Label, QualifiedApiName, Description__c, Code__c, Document_API__c, Filter_Field_API__c, Filter_Field_Operator__c, 
                                                  Filter_Field_Value__c from ACFS_Document__mdt where Display_On_Registration_Screen__c=true order by Document_API__c asc];
            
            Map<String,ACFS_Document__mdt> documentAPIMap = new Map<String,ACFS_Document__mdt>();
            System.debug('@@@@MDT' + documents);
            
            List<String> additionalFields = new List<String>();
            List<String> fieldNamesList  = new List<String>();   
            for (ACFS_Document__mdt document : documents){
                
                fieldNamesList.add(document.Document_API__c);
                
                documentAPIMap.put(document.Document_API__c, document);
                
                if(String.isNotBlank(document.Filter_Field_API__c)){
                    additionalFields.add(document.Filter_Field_API__c);
                }
            }
            
            List<String> fieldsToQuery = new List<String>();
            fieldsToQuery.addAll(fieldNamesList);
            fieldsToQuery.addAll(additionalFields);
            
            
            String soql  = 'SELECT '+String.join(fieldsToQuery, ', ')+' FROM ACFS_Container__c where id=:containerId';
            System.debug('@ query' + soql);
            
            //Get Container to copy from
            List<ACFS_Container__c> containersFromList = Database.query(soql);
            
            //If List is not empty
            if(!containersFromList.isEmpty()){
                sObject copyFromContainer = containersFromList.get(0);
                
                if(!fieldNamesList.isEmpty()){
                    
                    for(String fieldNameAPI: fieldNamesList){
                        boolean value = (boolean) copyFromContainer.get(fieldNameAPI);
                        // if(!value){
                        ACFS_Document__mdt document = documentAPIMap.get(fieldNameAPI);
                        boolean shouldInclude = checkCondition(copyFromContainer,document);
                        
                        if(shouldInclude){
                            documentsTobeUploaded.add(document.Description__c);
                            documentsTobeUploadedValues.add(fieldNameAPI);                        
                        }
                        
                        
                        //  }
                    }
                }
                
            }
            
        }catch(Exception exp){
            documentsTobeUploaded = new List<String>();
            documentsTobeUploadedValues = new List<String>();
            System.debug('Unable to get container information');
        }        
        //  Object fldObj=c.get(fieldName);
        
        //Create a Results object to hold the return values
        Results response = new Results();
        
        //Add the return values to the Results object
        response.documentList = documentsTobeUploaded;
        response.documentListValues = documentsTobeUploadedValues;
        response.needDocuments = documentsTobeUploaded.isEmpty()?false:true;
        
        return response;        
    } 
    
    
    public static boolean checkCondition(SObject copyFromContainer,ACFS_Document__mdt document){
        boolean shdInclude = true;
        try{
            
            if(String.isBlank(document.Filter_Field_API__c)) return shdInclude;
            
            String filterFieldApi = document.Filter_Field_API__c;
            String filterOperator = document.Filter_Field_Operator__c;
            String filterFieldValue = document.Filter_Field_Value__c;
            String value = (String)copyFromContainer.get(filterFieldApi);
            
            if(filterOperator == 'IN'){
                
                List<String> valueList = filterFieldValue.split(',');
                shdInclude = valueList.contains(value);
                
            }else if(filterOperator == '='){
                shdInclude = filterFieldValue.equalsIgnoreCase(value);			                
            }else if(filterOperator == '!='){
                shdInclude = !filterFieldValue.equalsIgnoreCase(value);			
            }
            
        }Catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_GETDocumentsList', 'checkCondition' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);             
        }
        
        return shdInclude;
    }
    
    public class Requests {
        
        @InvocableVariable(label='Container Id' description='Please Enter Container Id' required=true)
        public String containerId;
        
    }
    
    public class Results {
        @InvocableVariable(label='List Of Documents')
        public List<String> documentList;
        @InvocableVariable(label='List Of Documents Values')
        public List<String> documentListValues;
        @InvocableVariable(label='Flag to check documents are needed')
        public boolean needDocuments;
    }
}