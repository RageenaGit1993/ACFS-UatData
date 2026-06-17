trigger ACFS_UserTrigger on User (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_UserTriggerHandler());
}