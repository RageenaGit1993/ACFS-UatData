trigger ACFS_OrderTrigger on Order (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_OrderTriggerHandler());
}