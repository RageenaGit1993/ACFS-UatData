public with sharing class ACFS_BulkContainerDocumentUpload { 

    @AuraEnabled(Cacheable = true)
    public static DataTableResponse getContainerData( String searchField, String textkey) {

        //To hold the table hearders
        List<DataTableColumns> lstDataColumns = new List<DataTableColumns>();
        //The final wrapper response to return to component
        DataTableResponse response = new DataTableResponse();

        if(String.isBlank(textkey)){
            System.debug('Is NULL '+textkey);
            textkey = ' = \''+textkey+'\'';
        }else{
            System.debug('Value = '+textkey);
            textkey = '%' + textkey + '%';
            textkey = ' LIKE \''+textkey+'\'';
        }
       
        System.debug('textkey = '+textkey);

       String searchquery =Label.ACFS_Container_Search;
       String soqlQuery = searchquery + ' and '+searchField+textkey;

        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Schema.SObjectType containerSchema = schemaMap.get('ACFS_Container__c');
        Map<String, Schema.SObjectField> fieldMap = containerSchema.getDescribe().fields.getMap();  

        List<String> queryFields = searchquery.substringBefore('From').split(',');
       
        for(Integer i =1; i<queryFields.size() ; i++){
            String fieldApiName = queryFields[i].trim();
            String fieldLabel = fieldMap.get(fieldApiName).getDescribe().getLabel();

            System.debug('##Field API Name = '+fieldApiName);// list of all field API name         
            System.debug('##Field Label = '+fieldLabel);//It provides to get the object fields label.

            DataTableAttribute typeAttributes ;//= new DataTableAttribute();
            String fieldType = 'Text';
           if(fieldApiName == 'Name'){
                fieldApiName = 'ContainerURL';
                fieldType = 'url';                
                typeAttributes = new DataTableAttribute(new DataTableAttributeLabel('Name'), '_blank');
            }
            
            //Create a wrapper instance and store label, fieldname and type.
            DataTableColumns datacolumns = new DataTableColumns(fieldLabel ,fieldApiName,fieldType, typeAttributes);
            lstDataColumns.add(datacolumns);
        }

       

        System.debug('soqlQuery --> '+soqlQuery);
        list<ACFS_Container__c> containerList =  Database.query(soqlQuery);
        response.lstDataTableColumns = lstDataColumns;
        response.lstDataTableData = containerList;

        System.debug('Columns'+ JSON.serialize(response.lstDataTableColumns));
        System.debug('Data'+ JSON.serialize(response.lstDataTableData));
        return response;
    }

    //Wrapper class to hold Columns with headers
    public class DataTableAttributeLabel {
        @AuraEnabled
        public String fieldName {get;set;}
        
        
        //Create and set three variables label, fieldname and type as required by the lightning:datatable
        public DataTableAttributeLabel(String fieldName){
            this.fieldName = fieldName;
        }
    }

    //Wrapper class to hold Columns with headers
    public class DataTableAttribute {
        @AuraEnabled
        public DataTableAttributeLabel label {get;set;}
        @AuraEnabled      
        public String target {get;set;}
        
        
        //Create and set three variables label, fieldname and type as required by the lightning:datatable
        public DataTableAttribute(DataTableAttributeLabel label, String target){
            this.label = label;
            this.target = target;
        }
    }

    //Wrapper class to hold Columns with headers
    public class DataTableColumns {
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled      
        public String fieldName {get;set;}
        @AuraEnabled
        public String type {get;set;}
        @AuraEnabled
        public DataTableAttribute typeAttributes {get;set;}
        
        
        //Create and set three variables label, fieldname and type as required by the lightning:datatable
        public DataTableColumns(String label, String fieldName,String fieldType, DataTableAttribute typeAttributes){
            this.label = label;
            this.fieldName = fieldName;
            this.type = fieldType; 
            this.typeAttributes = typeAttributes;
        }
    }
    
    //Wrapper calss to hold response - This response is used in the lightning:datatable component
    public class DataTableResponse {
        @AuraEnabled
        public List<DataTableColumns> lstDataTableColumns {get;set;}
        @AuraEnabled
        public List<sObject> lstDataTableData {get;set;}                
        
        public DataTableResponse(){
            lstDataTableColumns = new List<DataTableColumns>();
            lstDataTableData = new List<sObject>();
        }
    }

    @InvocableMethod
    public static List <Results> updateContainers(List<Requests> requestList){

        String fieldAPI = requestList[0].fieldAPI;
        String containerId = requestList[0].containerId;
        String documentCode = requestList[0].documentCode;
        String remarks = requestList[0].remarks;
        List<Id> contentDocumentIds = requestList[0].contentDocumentIds;
        String selectedContainerIds = requestList[0].selectedContainerIds;

        Map<String,ACFS_Container__c> containerMap = new Map<String,ACFS_Container__c>();
        Map<String,Id> containerNameMap = new Map<String,Id>();
        List<ContentVersion> newCV = new List<ContentVersion>();
        List<ContentDocumentLink> documentLink = new List<ContentDocumentLink>();
        List<ACFS_Document_Exchange_SF_CC__e> platformEventList = new List<ACFS_Document_Exchange_SF_CC__e>();
        List<Id> listContainerIds = new  List<Id>();
        

        System.debug('fieldAPI --> '+fieldAPI);
        System.debug('containerId --> '+containerId);
        System.debug('requestList[0].contentDocumentIds --> '+requestList[0].contentDocumentIds);
        System.debug('contentDocumentIds --> '+contentDocumentIds);
        System.debug('selectedContainerIds --> '+selectedContainerIds);

        //Create a Results object to hold the return values
        Results response = new Results();
        //Add the return values to the Results object
        response.successMessage = 'Successful';
        response.isSuccess = true;

        listContainerIds = selectedContainerIds.split(',');
        System.debug('listContainerIds --> '+listContainerIds);

        try{
            //Get List of Containers
            List<ACFS_Container__c> containerList = [Select Id, Name, CC_Container_Key__c,CC_Branch_Code__c,CC_Order_Ref__c from ACFS_Container__c where  Id in: listContainerIds];

            System.debug('containerList --> '+containerList);

            //Get Document Version List to Clone
            List<ContentVersion> cVersionList = [SELECT Id, VersionData, FileType, Title, FileExtension, Document_Type__c, Container_No__c, Remarks__c, CC_Uploaded_Date_Time__c, CC_Uploaded_Date_Time_Text__c FROM ContentVersion WHERE ContentDocumentId in: contentDocumentIds];

            System.debug('cVersionList --> '+cVersionList);

            //loop through the Content Version List to create Content Version Records for other containers in the order
            for(ContentVersion cVersion : cVersionList){

                for(ACFS_Container__c container : containerList){

                    containerNameMap.put(container.Name, container.Id);
                    containerMap.put(container.Name, container);

                    ContentVersion cv = new ContentVersion();
                    cv.VersionData = cVersion.VersionData;
                    cv.Title = cVersion.Title;
                    cv.PathOnClient = cVersion.Title+'.'+cVersion.FileType;
                    cv.Document_Type__c = cVersion.Document_Type__c;
                    cv.Container_No__c = container.Name;
                    cv.Remarks__c = cVersion.Remarks__c;
                    cv.CC_Uploaded_Date_Time__c = cVersion.CC_Uploaded_Date_Time__c;
                    cv.CC_Uploaded_Date_Time_Text__c = cVersion.CC_Uploaded_Date_Time_Text__c;

                    newCV.add(cv);

                }

            }

            System.debug('newCV --> '+newCV);
            insert newCV;                  

            System.debug('contentDocumentIds --> '+contentDocumentIds);
            System.debug('contentDocumentIds Size --> '+contentDocumentIds.size());
            List<ContentDocumentLink> docLinks= [SELECT ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE ContentDocumentId in: contentDocumentIds order by Visibility desc];
            
            System.debug('docLinks --> '+docLinks);
            System.debug('docLinks Size --> '+docLinks.size());

            List<ContentVersion> createdContentVersionList = [SELECT Id, ContentDocumentId,Container_No__c FROM ContentVersion WHERE Id in: newCV];
            System.debug('createdContentVersionList --> '+createdContentVersionList);     
            System.debug('createdContentVersionList Size --> '+createdContentVersionList.size());     

            List<Id> docIds = new List<Id>();
            List<String> documentUniqueIds = new List<String>();
            String uniqueID= '';
            // Create Content Document Link for the new containers
            for(ContentDocumentLink dLink : docLinks){
                                
                if(dLink.Visibility == 'InternalUsers'){
                    docIds.add(dLink.ContentDocumentId);
                    for(ContentVersion cVersion : createdContentVersionList){

                        uniqueID = containerNameMap.get(cVersion.Container_No__c) +'-'+cVersion.ContentDocumentId +'-'+ dLink.ShareType +'-'+dLink.Visibility;

                        if(!documentUniqueIds.contains(uniqueID)){
                            //Create ContentDocumentLink 
                            ContentDocumentLink cdl = New ContentDocumentLink();
                            cdl.LinkedEntityId = containerNameMap.get(cVersion.Container_No__c);
                            cdl.ContentDocumentId = cVersion.ContentDocumentId;
                            cdl.ShareType = dLink.ShareType;
                            cdl.Visibility = dLink.Visibility;

                            documentUniqueIds.add(uniqueID);

                            documentLink.add(cdl);
                            System.debug('documentLink --> '+documentLink);                        
                            System.debug('documentCode --> '+documentCode);
                            if(documentCode != ''){
                                ACFS_Container__c container = containerMap.get(cVersion.Container_No__c);

                               // Platform Events need to be fired for the new documents
                               ACFS_Document_Exchange_SF_CC__e peEvent = new ACFS_Document_Exchange_SF_CC__e();
                                peEvent.Branch_Code__c  = container.CC_Branch_Code__c ;
                                peEvent.Company_Code__c  = 'MB' ;
                                peEvent.Container_Id__c  = container.Id ;
                                peEvent.Container_Key__c  = container.CC_Container_Key__c ;
                                peEvent.Container_No__c  = container.Name ;
                                peEvent.Direction__c  = 'OUT' ;
                                peEvent.Document_ID__c  = cVersion.ContentDocumentId ;
                                peEvent.File_ID__c  =  cVersion.Id;
                                peEvent.File_Type__c  = documentCode ;
                                peEvent.Order_No__c  = container.CC_Order_Ref__c ;
                                peEvent.Remarks__c  = remarks ;

                                platformEventList.add(peEvent);
                            }
                        }
                    }
                }else if(!docIds.contains(dLink.ContentDocumentId)){ // For All Users
                    
                    docIds.add(dLink.ContentDocumentId);
                    for(ContentVersion cVersion : createdContentVersionList){

                        uniqueID = containerNameMap.get(cVersion.Container_No__c) +'-'+cVersion.ContentDocumentId +'-'+ dLink.ShareType +'-'+dLink.Visibility;

                        if(!documentUniqueIds.contains(uniqueID)){
                            //Create ContentDocumentLink 
                            ContentDocumentLink cdl = New ContentDocumentLink();
                            cdl.LinkedEntityId = containerNameMap.get(cVersion.Container_No__c);
                            cdl.ContentDocumentId = cVersion.ContentDocumentId;
                            cdl.ShareType = dLink.ShareType;
                            cdl.Visibility = dLink.Visibility;
                            
                            documentUniqueIds.add(uniqueID);

                            documentLink.add(cdl);
                            System.debug('documentLink All Users--> '+documentLink);
                            System.debug('documentCode All Users--> '+documentCode);
                            if(documentCode != ''){
                                ACFS_Container__c container = containerMap.get(cVersion.Container_No__c);

                                // Platform Events need to be fired for the new documents
                                ACFS_Document_Exchange_SF_CC__e peEvent = new ACFS_Document_Exchange_SF_CC__e();
                                peEvent.Branch_Code__c  = container.CC_Branch_Code__c ;
                                peEvent.Company_Code__c  = 'MB' ;
                                peEvent.Container_Id__c  = container.Id ;
                                peEvent.Container_Key__c  = container.CC_Container_Key__c ;
                                peEvent.Container_No__c  = container.Name ;
                                peEvent.Direction__c  = 'OUT' ;
                                peEvent.Document_ID__c  = cVersion.ContentDocumentId ;
                                peEvent.File_ID__c  =  cVersion.Id;
                                peEvent.File_Type__c  = documentCode ;
                                peEvent.Order_No__c  = container.CC_Order_Ref__c ;
                                peEvent.Remarks__c  = remarks ;

                                platformEventList.add(peEvent);
                            }
                        }
                    }
                        
                }
            }
            
            System.debug('Total documentLink --> '+documentLink);
            System.debug('documentLink size --> '+documentLink.size());
            insert documentLink;

            System.debug('peList --> '+platformEventList);
            if(platformEventList.size() > 0){
                List<Database.SaveResult> results = EventBus.publish(platformEventList);

                for (Database.SaveResult sr : results) {
                    if (sr.isSuccess()) {
                        System.debug('Successfully published event.');
                    } else {
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('Error returned: ' +
                                        err.getStatusCode() +
                                        ' - ' +
                                        err.getMessage());
                        }
                    }
                }
            }

        }Catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_AttachDocumentsToContainer', 'updateContainers' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);  
            response.successMessage = ex.getMessage();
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
        
        /*@InvocableVariable(label='Order Id' description='Please Enter Order Id' required=true)
        public String orderId;*/

        @InvocableVariable(label='Content Document Ids' description='Provide List of Content Document Ids' required=true)
        public List<String> contentDocumentIds;
        
        @InvocableVariable(label='Document Code' description='Please provide Document Code')
        public String documentCode;

        @InvocableVariable(label='Remarks' description='Remarks')
        public String remarks;

        @InvocableVariable(label='Selected Container Ids' description='Provide List of Other Container Ids')
        public String selectedContainerIds;
    }
    
    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
        @InvocableVariable(label='Success Flag')
        public boolean isSuccess;
    }
}