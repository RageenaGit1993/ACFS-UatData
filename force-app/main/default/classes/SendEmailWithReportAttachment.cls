public class SendEmailWithReportAttachment {

 public Report_Schedule__c myobj {get; set;}

   public SendEmailWithReportAttachment(ApexPages.STandardController ctr){
      myobj = (Report_Schedule__c)ctr.getRecord();
   }

   public pageReference updateMe() {
     //Do the update/DML here
    ApexPages.PageReference rept = new ApexPages.PageReference('/00O0p000000bmlPEAQ?excel=1&isdtp=p1');
        List<Messaging.EmailFileAttachment> attnt = new list<Messaging.EmailFileAttachment>();
        Messaging.EmailFileAttachment attnt1=new Messaging.EmailFileAttachment();
       //attachment.setBody(Blob.valueof(report.getContent().toString()));
    system.debug(Blob.valueof(rept.getContent().toString()));
        attnt1.setBody(Blob.valueof(rept.getContent().toString()));
    attnt1.setFileName('report.xls');
        attnt1.setContentType('application/vnd.ms-excel');
    
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setFileAttachments(new Messaging.EmailFileAttachment[] { attnt1 } );
        message.setSubject('Report');
    
        message.setPlainTextBody('The report is attached.');
        message.setToAddresses( new String[] { 'prashanth.laxmi@tquilaanz.com','welliam.tan@gmail.com' } );
        Messaging.sendEmail( new Messaging.SingleEmailMessage[] { message } );
return null;
   }

}