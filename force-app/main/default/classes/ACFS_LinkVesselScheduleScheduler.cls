global class ACFS_LinkVesselScheduleScheduler implements Schedulable {
    global void execute(SchedulableContext ctx) {
        Database.executeBatch(new ACFS_LinkVesselScheduleBatchJob(true),200);
    }
}