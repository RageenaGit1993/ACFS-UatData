trigger ACFS_EDOContainerTrigger on ACFS_EDO_Container__c (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_EdoContainerTriggerHandler());
}