global class EDOPIN_Scheduler implements Schedulable {
   global void execute(SchedulableContext sc) {
       EDOPIN_StatusUpdateBatch batchJob = new EDOPIN_StatusUpdateBatch();
       Database.executeBatch(batchJob);
   }
}