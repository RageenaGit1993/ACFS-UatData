global with sharing class ACFS_GetUploadedDocumentsList {
    
    @InvocableMethod
    public static List<Result> getUploadedDocumentList(List<Request> requestList){
        
        
        
        //Wrap the Results object in a List container 
        List<Result> responseWrapper= new List<Result>();
        
        for(Request request: requestList){       
            
            String containerId = request.containerId;
            
            //Create a Results object to hold the return values
            Result response = new Result();
            response.documentList = getDocumentList(containerId);
            response.hasDocuments =  response.documentList.isEmpty()?false:true;
            
            //Add the return values to the Results object
            responseWrapper.add(response);
            
        }
        
        
        return responseWrapper; 
        
    }
    
    public static List<ACFS_DocumentInfo> getDocumentList(String containerId){
        
        List<ACFS_DocumentInfo> documentsTobeUploaded = new List<ACFS_DocumentInfo>();
        List<String> documentsUploaded = new List<String>();
        
        try{
            
            List<ACFS_Document__mdt> documents = [select  Label, QualifiedApiName, Description__c, Code__c, Document_API__c, Filter_Field_API__c, Filter_Field_Operator__c, 
                                                  Filter_Field_Value__c from ACFS_Document__mdt where Display_On_Registration_Screen__c=true order by Document_API__c asc];
            
            Map<String,ACFS_Document__mdt> documentAPIMap = new Map<String,ACFS_Document__mdt>();
            System.debug('@@@@MDT' + documents);
            
            List<String> fieldNamesList  = new List<String>();   
            for (ACFS_Document__mdt document : documents){
                
                fieldNamesList.add(document.Document_API__c);            
                documentAPIMap.put(document.Document_API__c, document);
                
            }
            
            List<String> fieldsToQuery = new List<String>();
            fieldsToQuery.addAll(fieldNamesList);
            
            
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
                        if(value){
                            ACFS_Document__mdt document = documentAPIMap.get(fieldNameAPI);
                            documentsUploaded.add(document.Description__c);
                        }
                    }
                }
                
                
                if(!documentsUploaded.isEmpty())  {
                    
                    List<ContentDocumentLink> contentDocumentLinks= [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=: containerId];
                    
                    if(!contentDocumentLinks.isEmpty()){
                        
                        List<Id> contentDocumentIds = new List<Id>();
                        
                        for(ContentDocumentLink contentDocumentLink: contentDocumentLinks){
                            contentDocumentIds.add(contentDocumentLink.ContentDocumentId);
                        }
                        
                        List<ContentVersion> contentVersionList = [select Id,Document_Type__c,ContentDocumentId, Remarks__c from ContentVersion 
                                                                   where Document_Type__c !=null 
                                                                   and Document_Type__c=:documentsUploaded
                                                                   and ContentDocumentId=:contentDocumentIds];
                        if(!contentVersionList.isEmpty()){
                            
                            for(ContentVersion contentVersion: contentVersionList){
                                ACFS_DocumentInfo docInfo = new ACFS_DocumentInfo();
                                docInfo.documentType =   contentVersion.Document_Type__c;
                                docInfo.documentId = contentVersion.ContentDocumentId;
                                docInfo.documentVersionId = contentVersion.Id;
                                docInfo.documentRemark = contentVersion.Remarks__c;
                                
                                documentsTobeUploaded.add(docInfo);
                            }
                        }
                    } //end of  if(!contentDocumentLinks.isEmpty()){
                    
                }//  end of if(!contentDocumentLinks.isEmpty()){
                
            } //End of   if(!contentDocumentLinks.isEmpty()){       
            //  Object fldObj=c.get(fieldName);
            
        }catch(Exception exp){
            documentsTobeUploaded = new List<ACFS_DocumentInfo>();
            System.debug('Unable to get container information');
        }
        
        return documentsTobeUploaded;
    }
    
    public class Request {
        
        @InvocableVariable(label='Container Id' description='Please Enter Container Id' required=true)
        public String containerId;
        
    }
    
    public class Result {
        
        @InvocableVariable(label='List Of Documents')
        public List<ACFS_DocumentInfo> documentList;
        
        @InvocableVariable(label='Flag to check documents are there')
        public boolean hasDocuments;
    }
}