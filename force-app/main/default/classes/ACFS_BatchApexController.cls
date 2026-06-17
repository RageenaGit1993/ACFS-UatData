public class ACFS_BatchApexController {
	@AuraEnabled
    public static Id executeBatchJob(String ids){
        Id batchJobId = Database.executeBatch(new ACFS_LinkVesselScheduleBatchJob(ids), 1);
        return batchJobId;
    }

    @AuraEnabled
    public static AsyncApexJob getBatchJobStatus(Id jobID){
        AsyncApexJob jobInfo = [SELECT Status, NumberOfErrors,JobItemsProcessed,TotalJobItems FROM AsyncApexJob WHERE Id = :jobID];
        return jobInfo;
    }
}