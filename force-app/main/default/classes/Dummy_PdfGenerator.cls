public with sharing class Dummy_PdfGenerator {
    
    public Dummy_Object__c con{get;set;}
    public String currentRecordId{get;set;}
 
    public Dummy_PdfGenerator(){
        System.debug('This is first');
        currentRecordId  = ApexPages.CurrentPage().getparameters().get('Name');
        if(currentRecordId != null && String.isNotBlank(currentRecordId)){
            //con = [SELECT Id, Name, Email FROM Contact WHERE Id =:currentRecordId];
            Dummy_Object__c cont = new Dummy_Object__c();
            cont.Name = currentRecordId;
            cont.Container_Size__c = ApexPages.CurrentPage().getparameters().get('continerSize');
            cont.Weight__c = ApexPages.CurrentPage().getparameters().get('weight');

            con = cont;
        }
    }
 
    @invocableMethod(label='CWD Document Generation')
    public static  List <Results> sendPdf(List<InputVariables> requests) {

        InputVariables req = requests[0];
        System.debug('This is second');
        PageReference pdf = new pagereference('/apex/CWD_Document');
        pdf.getParameters().put('Name', req.Name);
        pdf.getParameters().put('continerSize', req.continerSize);
        pdf.getParameters().put('weight', req.weight);
     
        Blob body;
        try {
            // returns page as a PDF
            body = pdf.getContent();
        } catch (Exception e) {
            body = Blob.valueOf('data');
        }
 
        //insert content version
        ContentVersion CV = new ContentVersion();
        CV.Title = 'TechdicerContact.pdf';
        CV.PathOnClient = 'TechdicerContact.pdf';
        CV.VersionData = body;
        CV.FirstPublishLocationId = req.recordId;
        insert CV;
         
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setContentType('application/pdf');
        attach.setFileName('TechdicerContact.pdf');
        attach.Body = body;
 
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] {'amey.kaisare@tquilaanz.com'});
        mail.setSubject('Generate PDF from Apex Salesforce');
        mail.setHtmlBody('Generate PDF from Apex Salesforce');
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] {attach}); 
        // Send the email
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

        //Create a Results object to hold the return values
        Results response = new Results();
        
        //Add the return values to the Results object
        response.successMessage = 'Email sent Successfully with PDF.';
        
        //Wrap the Results object in a List container 
        List<Results> responseWrapper= new List<Results>();
        responseWrapper.add(response);
        return responseWrapper; 
    }

    public class InputVariables{

        @InvocableVariable(label='Record Id')
        public String recordId;

        @InvocableVariable(label='Name')
        public String Name;

        @InvocableVariable(label='Container Size')
        public String continerSize;

        @InvocableVariable(label='Weight')
        public String weight;

    }

    public class Results {
        @InvocableVariable(label='Success Message')
        public String successMessage;
    }
}