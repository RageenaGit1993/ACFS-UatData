trigger ACFS_ContainerEventSummaryTrigger on ACFS_Container_Event_Summary__c (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_ContainerEventSummaryTriggerHandler());
}