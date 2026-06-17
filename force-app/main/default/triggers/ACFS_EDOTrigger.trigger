trigger ACFS_EDOTrigger on ACFS_EDO__c(before insert, after insert,before update, after update, after delete, before delete) {
    System.debug('@Trigger ACFS_EDOTriggerHandler');
	TriggerDispatcher.Run(new ACFS_EDOTriggerHandler());
}