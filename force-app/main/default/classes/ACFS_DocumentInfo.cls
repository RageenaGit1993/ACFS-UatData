public with sharing class ACFS_DocumentInfo {
        @AuraEnabled @InvocableVariable public String documentType;
        @AuraEnabled @InvocableVariable public String documentId;
        @AuraEnabled @InvocableVariable public String documentVersionId;
        @AuraEnabled @InvocableVariable public String documentRemark;
}