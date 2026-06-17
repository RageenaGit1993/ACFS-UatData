public with sharing class ACFS_NotificationEmailInvocable {
    
     @InvocableMethod(label='Send Email Notification' description='Send Email Notification')
    public static void sendEmailNotifications(List<FlowInputs> request){ 

        List<Id> containersIds = new List<ID>{request[0].containersId};                
        System.enqueueJob(new ACFS_NotificationEmailQueueable(containersIds, request[0].notificationType));
        
    }

    public class FlowInputs{
        
        @InvocableVariable
        public Id containersId;
        
        @InvocableVariable
        public String notificationType;
    }

}