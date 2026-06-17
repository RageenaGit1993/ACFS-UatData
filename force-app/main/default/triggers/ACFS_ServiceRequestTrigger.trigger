trigger ACFS_ServiceRequestTrigger on ACFS_Service_Request__c (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_ServiceRequestTriggerHandler());
}