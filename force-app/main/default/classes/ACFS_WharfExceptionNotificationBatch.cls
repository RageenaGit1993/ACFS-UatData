global class ACFS_WharfExceptionNotificationBatch implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{

    public String whereClause = '';
    
    public ACFS_WharfExceptionNotificationBatch() {     
        
        this.whereClause =Label.ACFS_WHARF_EXCEPTION_NOTIFICATION;  
    }

    //start
    global Database.QueryLocator start(Database.BatchableContext BC){

        /*  */

        String soql = 'select id, Wharf_Ex_Notification_Date__c, Customer__c, Port_Time_Slot_FROM_Date__c, Port_Time_Slot_TO_Date__c from ACFS_Container__c';        
        
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }  

        System.debug('@ACFS_WharfExceptionNotificationBatch soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }

    //execute
    global void execute(Database.BatchableContext BC, List<ACFS_Container__c> Scope){

        //List<ACFS_Container__c> containersList = new List<ACFS_Container__c>();
        Map<String, Set<Id>> notificationMap = new Map<String, Set<Id>>();
        List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();

        try{
            if(!Scope.isEmpty() && Label.SEND_NOTIFICATION_EMAIL == 'YES'){
                for(ACFS_Container__c container: Scope){

                    System.debug(' -- Scope -- ');
    
                    if((container.Port_Time_Slot_TO_Date__c != null && container.Wharf_Ex_Notification_Date__c <= container.Port_Time_Slot_TO_Date__c ) ||
                    (container.Port_Time_Slot_TO_Date__c == null && container.Port_Time_Slot_FROM_Date__c != null && container.Wharf_Ex_Notification_Date__c <= container.Port_Time_Slot_FROM_Date__c)){
                        
                        if(notificationMap.get('Wharf Exception Notification') != null){
                            notificationMap.get('Wharf Exception Notification').add(container.Id);
                        }else{
                            notificationMap.put('Wharf Exception Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = container.Id;
                        containerWrapper.notificationType = 'Wharf Exception Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	
    
                        ACFS_Container__c cont = new ACFS_Container__c();
                        cont.Id = container.Id;
                        cont.Notification_Sent__c = true;
    
                        containersToUpdate.add(cont);
    
                    }
    
                }
    
                System.debug(' -- notificationMap -- '+notificationMap);

                if(!containerWrapperList.isEmpty()){
                    createEmailNotification(notificationMap, containerWrapperList);
                }
    
                if(!containersToUpdate.isEmpty()){
                    update containersToUpdate;
                }         
    
            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_WharfExceptionNotificationBatch','Error in ACFS_WharfExceptionNotificationBatch - '+ex.getMessage(), '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);           
        }   
        

    }

    //finish
    global void finish(Database.BatchableContext BC){
    }

    public static void createEmailNotification(Map<String, Set<Id>> notificationMap, List<ContainerWrapper> containerWrapperList){
        
        List<String> ntTypeNameList = new List<String>();

        for(String notificationType : notificationMap.keySet()){
            ntTypeNameList.add(notificationType);
        }

        //Get Notification Object 
        List<Notification__c> notificationTypeListFromDB = [select Notification_Type__c, Email_Group_Type__c, Email_Template_Name__c  
        from Notification__c where Active__c = true and Notification_Type__c=:ntTypeNameList];

        System.debug('notificationTypeListFromDB ACFS_WharfExceptionNotificationBatch --> '+notificationTypeListFromDB);

        //Create Map of Notification Type
        //Create Map of Notification Type
        List<Notification__c> notificationRecords = new List<Notification__c>();
        Map<String,List<Notification__c>> notificationTypeMap = new Map<String,List<Notification__c>>();
        List<String> emailTemplateList = new List<String>();
        for(Notification__c notification : notificationTypeListFromDB){
            System.debug('notification --> '+notification);
            if(notificationTypeMap.get(notification.Notification_Type__c) != null ){
                notificationRecords = notificationTypeMap.get(notification.Notification_Type__c);
                notificationRecords.add(notification);
            }else{
                notificationRecords.add(notification);
            }
            
            System.debug('emailTemplateList --> '+emailTemplateList);
            notificationTypeMap.put(notification.Notification_Type__c,notificationRecords);
            emailTemplateList.add(notification.Email_Template_Name__c);
        }
        
        System.debug('emailTemplateList --> '+emailTemplateList);

        //get email Template ids
        List<EmailTemplate> emailTemplateListFromDB = [select id,Name from EmailTemplate where Name=:emailTemplateList];
        System.debug('emailTemplateListFromDB --> '+emailTemplateListFromDB);
        
        //create map of emailTemplate to Id
        Map<String,Id> emailTemplateToIdMap = new Map<String,Id>();
        for(EmailTemplate emailTemplate: emailTemplateListFromDB){
            emailTemplateToIdMap.put(emailTemplate.Name,emailTemplate.Id);
        }

        System.debug('emailTemplateToIdMap --> '+emailTemplateToIdMap);

        //Enrich Container Wrapper with email template id and group tyope
        List<String> compositeKeyList = new List<String>();
        List<ContainerWrapper> wrapperList = new List<ContainerWrapper>();
                    
        for(ContainerWrapper wrapperObj: containerWrapperList){       
            List<Notification__c> notifications = notificationTypeMap.get(wrapperObj.notificationType);
            for(Notification__c notification : notifications){    
                
                ContainerWrapper wrapper = new ContainerWrapper();
                    wrapper.customerId = wrapperObj.customerId;  
                    wrapper.containerId = wrapperObj.containerId;    
                    wrapper.notificationType = wrapperObj.notificationType; 

                    wrapper.emailGroupType = notification.Email_Group_Type__c;
                    if(String.isNotBlank(notification.Email_Template_Name__c)){
                        wrapper.emailTemplateId = emailTemplateToIdMap.get(notification.Email_Template_Name__c);
                    } 
                          
                    if( wrapper.customerId!=null){
                        String customerId15Digit = String.valueOf(wrapper.customerId).substring(0, 15);
                        wrapper.compositeKey = customerId15Digit + '_' + wrapper.emailGroupType;
                        compositeKeyList.add(wrapper.compositeKey); 
                        wrapperList.add(wrapper);             
                    }

            }
        }

        System.debug('compositeKeyList --> '+compositeKeyList);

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
        for(ContainerWrapper wrapper: wrapperList){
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
    
        System.debug('emailwrapper' +JSON.serialize(wrapperList) );
        sendNotification(wrapperList);
    }

    public static void sendNotification(List<ContainerWrapper> containerWrapperList){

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