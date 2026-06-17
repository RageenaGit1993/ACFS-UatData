public with sharing class ACFS_CWDDocumentGenerator {
    
    public static final String FORM_HTML_START = '<HTML><BODY>';
    public static final String FORM_HTML_END = '</BODY></HTML>';

    public static void generateCWDPDF(ACFS_Container__c container) {

        System.debug('generateCWDPDF --> ');

        String pdfContent = '' + FORM_HTML_START;
        try
        {
            pdfContent = '' + FORM_HTML_START;
            pdfContent = pdfContent + '<H2>Container Information in PDF</H2>';
           
            //Dynamically grab all the fields to store in the PDF
            /*Map<String, Schema.SObjectType> sobjectSchemaMap = Schema.getGlobalDescribe();
            Schema.DescribeSObjectResult objDescribe = sobjectSchemaMap.get('Account').getDescribe();
            Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
           
            //Append each Field to the PDF
            for(Schema.SObjectField fieldDef : fieldMap.values())
            {
                Schema.Describefieldresult fieldDescResult = fieldDef.getDescribe();
                String name = fieldDescResult.getName();
                pdfContent = pdfContent + '<P>' + name + ': ' + account.get(name) + '</P>';
            }*/

            pdfContent = pdfContent + '<P>' + ' Container No' + ': ' + container.Name + '</P>';

            pdfContent = pdfContent + FORM_HTML_END;
        }catch(Exception e)
        {
            pdfContent = '' + FORM_HTML_START;
            pdfContent = pdfContent + '<P>THERE WAS AN ERROR GENERATING PDF: ' + e.getMessage() + '</P>';
            pdfContent = pdfContent + FORM_HTML_END;
        }

        generateDocument(container, pdfContent);
    }

    public static void generateDocument(ACFS_Container__c container, String pdfContent){

        System.debug('generateDocument --> ');
            
        ContentVersion fileToUpload = new ContentVersion();
        fileToUpload.ContentLocation = 'S'; // Salesforce. The other option is: 'E'
        fileToUpload.versionData = Blob.toPdf(pdfContent);
        fileToUpload.title = 'CWD_'+container.Name;
        fileToUpload.pathOnClient =fileToUpload.title + '.pdf';
        fileToUpload.Document_Type__c = 'CWD';
        fileToUpload.Container_No__c = container.Name;
        fileToUpload.Remarks__c = 'CWD Document Generated.';
        fileToUpload.CC_Uploaded_Date_Time__c = System.NOW();
        fileToUpload.CC_Uploaded_Date_Time_Text__c = string.valueOfGmt( System.NOW());
        Database.SaveResult saveCVResult;
        try {
            saveCVResult = Database.insert(fileToUpload);
        } catch (DmlException DMLE) {
            system.debug(
                'Failed to insert fileToUpload, error is: ' + dmle.getMessage()
            );
        }
    
        // Create a ContentDocument Link Record
        // First get the content document Id from ContentVersion
        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:fileToUpload.Id].ContentDocumentId;
        
        //Create ContentDocumentLink
        ContentDocumentLink linkToRecord = new ContentDocumentLink();
        linkToRecord.ContentDocumentId = contentDocumentId;
        linkToRecord.LinkedEntityId = container.Id; // RecordID of the patent
        linkToRecord.ShareType = 'I'; // Inferred permission
        linkToRecord.Visibility = 'InternalUsers';
        Database.SaveResult saveResult;
        
        try {
            saveResult = Database.insert(linkToRecord);
        } catch (DmlException DMLE) {
            system.debug(
                'Failed to insert fileToUpload, error is: ' + dmle.getMessage()
            );
        }
        
    }
}