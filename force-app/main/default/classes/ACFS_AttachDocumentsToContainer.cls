public with sharing class ACFS_AttachDocumentsToContainer {   
   

    @InvocableMethod
    public static List <Results> updateContainers(List<Requests> requestList){

        String fieldAPI = requestList[0].fieldAPI;
        String containerId = requestList[0].containerId;
        String orderId = requestList[0].orderId;
        String documentCode = requestList[0].documentCode;
        String remarks = requestList[0].remarks;
        List<Id> contentDocumentIds = requestList[0].contentDocumentIds;

        Map<String,ACFS_Container__c> containerMap = new Map<String,ACFS_Container__c>();
        Map<String,Id> containerNameMap = new Map<String,Id>();
        List<ContentVersion> newCV = new List<ContentVersion>();
        List<ContentDocumentLink> documentLink = new List<ContentDocumentLink>();
        List<ACFS_Document_Exchange_SF_CC__e> platformEventList = new List<ACFS_Document_Exchange_SF_CC__e>();

        //AP-1964
        ACFS_Container__c currentRec;
        if('AQIS DIRECTION' == documentCode){

            currentRec = [Select Id, Container_Hold_Status__c from ACFS_Container__c where id =: containerId];

        }
        

        System.debug('fieldAPI --> '+fieldAPI);
        System.debug('containerId --> '+containerId);
        System.debug('orderId --> '+orderId);

        System.debug('requestList[0].contentDocumentIds --> '+requestList[0].contentDocumentIds);
        System.debug('contentDocumentIds --> '+contentDocumentIds);

        //Create a Results object to hold the return values
        Results response = new Results();
        //Add the return values to the Results object
        response.successMessage = 'Successful';
        response.isSuccess = true;


        try{
            //Get List of Containers
            List<ACFS_Container__c> containerList = [Select Id, Name, CC_Container_Key__c,CC_Branch_Code__c,CC_Order_Ref__c from ACFS_Container__c where order__c =: orderId and Id !=: containerId];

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

            // Create Content Document Link for the new containers
            for(ContentDocumentLink dLink : docLinks){

                
                if(dLink.Visibility == 'InternalUsers'){
                    docIds.add(dLink.ContentDocumentId);
                    for(ContentVersion cVersion : createdContentVersionList){

                        //Create ContentDocumentLink 
                        ContentDocumentLink cdl = New ContentDocumentLink();
                        cdl.LinkedEntityId = containerNameMap.get(cVersion.Container_No__c);
                        cdl.ContentDocumentId = cVersion.ContentDocumentId;
                        cdl.ShareType = dLink.ShareType;
                        cdl.Visibility = dLink.Visibility;
                        documentLink.add(cdl);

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
                }else if(!docIds.contains(dLink.ContentDocumentId)){ // For All Users
                    
                    docIds.add(dLink.ContentDocumentId);
                    for(ContentVersion cVersion : createdContentVersionList){

                        //Create ContentDocumentLink 
                        ContentDocumentLink cdl = New ContentDocumentLink();
                        cdl.LinkedEntityId = containerNameMap.get(cVersion.Container_No__c);
                        cdl.ContentDocumentId = cVersion.ContentDocumentId;
                        cdl.ShareType = dLink.ShareType;
                        cdl.Visibility = dLink.Visibility;
                        documentLink.add(cdl);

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
            }
            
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
            

            String fetchContainers  = 'SELECT Id ,'+fieldAPI+' FROM ACFS_Container__c where order__c=:orderId';
                    System.debug('@ query' + fetchContainers);
                    List<ACFS_Container__c> containersofOrder = Database.query(fetchContainers);
                    List<ACFS_Container__c> containerstoUpdate = new List<ACFS_Container__c>();
                    //If List is not empty
                    if(!containersofOrder.isEmpty()){
                        for(ACFS_Container__c container: containersofOrder){
                            container.put(fieldAPI, true);

                            if(currentRec != null){
                                //container.put('Hold__c', currentRec.Hold__c);
                                container.put('Container_Hold_Status__c', currentRec.Container_Hold_Status__c);
                                container.put('Release_Remarks__c', currentRec.Release_Remarks__c);
                                container.put('Release_Date__c', currentRec.Release_Date__c);
                                //container.put('Value_Added_Services__c', currentRec.Value_Added_Services__c);
                            }

                            containerstoUpdate.add(container);
                        }                    
                        
                        if(containerstoUpdate.size() > 0){
                            Database.update(containerstoUpdate, false);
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
        
        @InvocableVariable(label='Order Id' description='Please Enter Order Id' required=true)
        public String orderId;

        @InvocableVariable(label='Content Document Ids' description='Provide List of Content Document Ids' required=true)
        public List<String> contentDocumentIds;
        
        @InvocableVariable(label='Document Code' description='Please provide Document Code')
        public String documentCode;

        @InvocableVariable(label='Remarks' description='Remarks')
        public String remarks;

    }
    
    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
        @InvocableVariable(label='Success Flag')
        public boolean isSuccess;

    }
}