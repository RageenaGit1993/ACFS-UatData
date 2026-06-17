public class ACFS_ContentManagerService {
    @AuraEnabled
    public static List<ContentVersion> fetchContentDocuments(Id recordId,boolean displayParentFiles){
        
        List<Id> recordList = new List<Id>();
        
        
        if(recordId!=null && displayParentFiles){
            List<ACFS_Container__c> containerList = [select id,Order__c from ACFS_Container__c where id=:recordId limit 1];
            if(!containerList.isEmpty()){
                Id orderId = containerList[0].Order__c;
                if(orderId!=null)  recordList.add(orderId);
                
                if(orderId!=null){
                    Map<Id,ACFS_Container__c> containerListMap = new Map<Id,ACFS_Container__c>([select id from ACFS_Container__c where Order__c=:orderId]);
                    recordList.addAll(containerListMap.keyset());
                }
            }
            
            //recordList.add(recordId);
        }
        
        List<ContentDocumentLink> contentDocumentList = [SELECT ContentDocumentId, LinkedEntityId 
                                                         FROM   ContentDocumentLink 
                                                         WHERE  LinkedEntityId =: recordList];
        System.debug('@recordId'+recordId);
        System.debug('@contentDocumentList'+contentDocumentList);
        Set<Id> contentDocumentIdSet = new Set<Id>();
        
        for(ContentDocumentLink cdl : contentDocumentList){
            contentDocumentIdSet.add(cdl.ContentDocumentId);
        }
        
        // List<ContentVersion> contentVersionList = [SELECT Id, VersionData, FileType, Title, FileExtension,Document_Type__c,Container_No__c,Remarks__c,
        //                                            CC_Uploaded_Date_Time__c, CC_Uploaded_Date_Time_Text__c,
        //                                            ContentDocument.CreatedBy.Name, ContentDocument.ContentSize,
        //                                            CreatedDate, ContentDocumentId, ContentDocument.FileType
        //                                            FROM   ContentVersion 
        //                                            WHERE  ContentDocumentId IN : contentDocumentIdSet and Document_Type__c != null 
        //                                            order by CreatedDate asc];
        List<ContentVersion> contentVersionList = [SELECT Id, FileType, Title, FileExtension,Document_Type__c,Container_No__c,Remarks__c,
                                                        CC_Uploaded_Date_Time__c, CC_Uploaded_Date_Time_Text__c,
                                                        ContentDocument.CreatedBy.Name, ContentDocument.ContentSize,
                                                        CreatedDate, ContentDocumentId, ContentDocument.FileType
                                                        FROM   ContentVersion 
                                                        WHERE  ContentDocumentId IN : contentDocumentIdSet and Document_Type__c != null 
                                                        order by CreatedDate asc];
         System.debug('@contentVersionList'+contentVersionList);
        return contentVersionList;
    }
    
        @AuraEnabled
    public static void deleteDoc(Id docId){
        ContentDocument conDoc = new ContentDocument(Id = docId);
        delete conDoc;
    }
}