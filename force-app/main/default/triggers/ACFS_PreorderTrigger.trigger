trigger ACFS_PreorderTrigger on Preorder__c (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_PreorderTriggerHandler());
}