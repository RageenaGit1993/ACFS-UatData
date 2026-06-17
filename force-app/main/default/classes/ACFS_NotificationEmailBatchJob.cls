/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_NotificationEmailBatchJob
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   31-01-2022   TQDev   							Initial Version

**/

public class ACFS_NotificationEmailBatchJob implements Database.Batchable<sObject>, Database.Stateful {
    // instance member to retain state across transactions
    public Integer recordsProcessed = 0;
    public List<Id> containerIds = new List<Id>();
    public List<string> statusList = new List<String>();
    public String whereClause = '';
    public String notificationType = '';

    public ACFS_NotificationEmailBatchJob(List<Id> containerIds){
  		this.containerIds = containerIds;
        this.whereClause = LABEL.NOTIFICATION_EMAIL_WHERE_CLAUSE;

    }

    public ACFS_NotificationEmailBatchJob(List<Id> containerIds, String notificationType){
        this.containerIds = containerIds;
        this.whereClause = LABEL.NOTIFICATION_EMAIL_WHERE_CLAUSE;
        this.notificationType = notificationType;

  }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        String soql = LABEL.NOTIFICATION_EMAIL_QUERY;
        
       
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += '  ' + this.whereClause;
        }        
        System.debug('@ACFS_NotificationEmailBatchJob soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){
        
        try{
            List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
            List<String> ntTypeNameList = new List<String>();
            //Create Wrapper
            for(ACFS_Container__c container: scope){
                ContainerWrapper containerWrapper = new ContainerWrapper();
                containerWrapper.containerId = container.Id;
                containerWrapper.notificationType = this.notificationType != '' ? this.notificationType :container.Notification_Type__c;                
                containerWrapper.customerId = container.Customer__c; 
                ntTypeNameList.add(this.notificationType != '' ? this.notificationType :container.Notification_Type__c);
				containerWrapperList.add(containerWrapper);	                
            }
            
            System.debug('ntTypeNameList --> '+ntTypeNameList);
            System.debug('containerWrapperList --> '+containerWrapperList);

            //Get Notification Object 
            List<Notification__c> notificationTypeListFromDB = [select Notification_Type__c, Email_Group_Type__c, Email_Template_Name__c  
                                                          	from Notification__c where Notification_Type__c=:ntTypeNameList];
            
            System.debug('notificationTypeListFromDB --> '+notificationTypeListFromDB);

            //Create Map of Notification Type
            Map<String,Notification__c> notificationMap = new Map<String,Notification__c>();
            List<String> emailTemplateList = new List<String>();
            for(Notification__c notification : notificationTypeListFromDB){
                notificationMap.put(notification.Notification_Type__c,notification);
                emailTemplateList.add(notification.Email_Template_Name__c);
            }
            
            //get email Template ids
            List<EmailTemplate> emailTemplateListFromDB = [select id,Name from EmailTemplate where Name=:emailTemplateList];
            
            //create map of emailTemplate to Id
            Map<String,Id> emailTemplateToIdMap = new Map<String,Id>();
            for(EmailTemplate emailTemplate: emailTemplateListFromDB){
                emailTemplateToIdMap.put(emailTemplate.Name,emailTemplate.Id);
            }
            
            
            //Enrich Container Wrapper with email template id and group tyope
            List<String> compositeKeyList = new List<String>();
            
            for(ContainerWrapper wrapper: containerWrapperList){
                Notification__c notification = notificationMap.get(wrapper.notificationType);
                if(notification!=null){
                    wrapper.emailGroupType = notification.Email_Group_Type__c;
                    if(String.isNotBlank(notification.Email_Template_Name__c)){
                        wrapper.emailTemplateId = emailTemplateToIdMap.get(notification.Email_Template_Name__c);
                    } 
                    
                    if( wrapper.customerId!=null){
                        String customerId15Digit = String.valueOf(wrapper.customerId).substring(0, 15);
                        wrapper.compositeKey = customerId15Digit + '_' + wrapper.emailGroupType;
                        compositeKeyList.add(wrapper.compositeKey);                       
                    }

                }
            }
            
            //Query Account Email Group to get the list 
            List<Account_Email_Group__c> accountEmailGroupListDB  = [select Id,Consignee__c, Email_Group__c, Email_Group_Type__c, CustomerIdToEmailGroup__c  
                                                                     from Account_Email_Group__c where CustomerIdToEmailGroup__c=:compositeKeyList];
            
            //Create map of account Email Group based on composite Key
            Map<String,Id> compositeKeyToEmailGroupIdMap = new Map<String,Id>();
            List<Id> emailGroupList = new List<Id>();
            for(Account_Email_Group__c accountEmailGroup : accountEmailGroupListDB){
                compositeKeyToEmailGroupIdMap.put(accountEmailGroup.CustomerIdToEmailGroup__c,accountEmailGroup.Email_Group__c);
                emailGroupList.add(accountEmailGroup.Email_Group__c);
            }
            
            //Get all the contacts related to the email group           
            List<Contact_Email_Group__c> contactEmailGroupListDB = [select Contact__r.Email, Email_Group__c from Contact_Email_Group__c where Email_Group__c=:emailGroupList];
            //Create Map of emailGroup id to contact List
            Map<Id,List<String>> emailGroupIdToEmailsMap = new Map<Id,List<String>>();
            
            for(Contact_Email_Group__c contactEmailGroup : contactEmailGroupListDB){
                
                List<String> emailList = emailGroupIdToEmailsMap.get(contactEmailGroup.Email_Group__c);
                if(emailList == null){
                    emailList = new List<String>();
                }
                if(String.isNotBlank(contactEmailGroup.Contact__r.Email)){
                    emailList.add(contactEmailGroup.Contact__r.Email);
                }                	
                emailGroupIdToEmailsMap.put(contactEmailGroup.Email_Group__c, emailList);
                
            }
            
            //Enrich Container Wrapper with email Address
            for(ContainerWrapper wrapper: containerWrapperList){
                String compositeKey = wrapper.compositeKey;
                //GetEmailGroupId
                if(String.isNotBlank(compositeKey)){
                    Id emailGroupId = compositeKeyToEmailGroupIdMap.get(compositeKey);
                
                    if(emailGroupId!=null){
                        List<String> emailList = emailGroupIdToEmailsMap.get(emailGroupId);
                        if(emailList!=null){
                            wrapper.emailIds = emailList;
                        }
                    }
                }
            }
            
            System.debug('emailwrapper' +JSON.serialize(containerWrapperList) );
            sendNotification(containerWrapperList);
        }Catch(Exception exp){
             System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_NotificationEmailBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog); 
        }
        
    }

	
    public static void sendNotification(List<ContainerWrapper> containerWrapperList)
    {
       Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
	  OrgWideEmailAddress orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: 'donotreply@auscfs.com' Limit 1];

        for(ContainerWrapper wrapper : containerWrapperList){
            if(wrapper.emailIds!=null && !wrapper.emailIds.isEmpty()){
                Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(wrapper.emailTemplateId, null, wrapper.containerId);
                email.setTargetObjectId(null);
                email.setSubject(email.getSubject());
                email.sethtmlBody(email.gethtmlBody());
                email.saveAsActivity = false;
                email.toAddresses =  wrapper.emailIds; 
                // Specify the address used when the recipients reply to the email. 
                //mail.setReplyTo('donotreply@auscfs.com');
                //Set Org Wide Email Address Id
				email.setOrgWideEmailAddressId(orgWideEmailAddress.Id);                
                messages.add(email);               
            }

        }

                
                
        if(!messages.isEmpty())  {
            Messaging.SendEmailResult[] results =   Messaging.sendEmail(messages);
            if (results[0].success)
            {
                System.debug('The email was sent successfully.');
            }
            else
            {
                System.debug('The email failed to send: ' + results[0].errors[0].message);
            }
        }              
       
        

    }

    public void finish(Database.BatchableContext bc){

    }
    
    public class ContainerWrapper{
        public Id containerId;
        public String notificationType;
        public Id emailTemplateId;
        public String emailGroupType;
        public String compositeKey;
        public Id customerId;
        public List<String> emailIds;
        
    }
}