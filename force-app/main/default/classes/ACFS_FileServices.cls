/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-04-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-04-2021   TQDev   Initial Version
**/
public with sharing class ACFS_FileServices {

    public class FileRecord{
        public String Id {get;set;}
        public String base64Data {get;set;}
        public String fileName {get;set;}
        public String documentType {get;set;}
    }
    /**
    * @description : save files from lwc with document type
    * @author : TQDev | 04-02-2020 
    * @param : files with base64 string
    **/
    @AuraEnabled
    public static String saveFiles(String strFilesList,String parentId,Boolean doCommit){
        try {
            
            if(String.isBlank(strFilesList) || String.isBlank(parentId)) return null;

            //Convert string to file wrapper
            List<FileRecord> fileRecords = (List<FileRecord>) JSON.deserializeStrict(strFilesList, List<FileRecord>.class);

            List<ContentVersion> filesList = new List<ContentVersion>();
            for(FileRecord fileRec : fileRecords){
                ContentVersion cv = new ContentVersion();
                cv.Title = fileRec.fileName;
                cv.PathOnClient = '/' + fileRec.fileName;
                cv.FirstPublishLocationId = parentId;
                cv.VersionData = EncodingUtil.base64Decode(EncodingUtil.urlDecode(fileRec.base64Data, 'UTF-8'));
                cv.IsMajorVersion = true;
                cv.Document_Type__c = fileRec.documentType;
                filesList.add(cv);
                fileRec.base64Data = null; //Clear file data
            }

            if(!doCommit) return JSON.serializePretty(filesList);

            insert filesList;
            for(Integer i=0; i<filesList.size(); i++){
                fileRecords[i].Id = filesList[i].Id;
            }
            return JSON.serializePretty(fileRecords);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

}