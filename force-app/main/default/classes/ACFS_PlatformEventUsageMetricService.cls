public class ACFS_PlatformEventUsageMetricService {
    
    public static List<ACFS_PlatformEventUsageMetric__c> updatePlatformEventUsageMetric(List<PlatformEventUsageMetric> peums){
       List<ACFS_PlatformEventUsageMetric__c> toUpdate = new List<ACFS_PlatformEventUsageMetric__c>();
                System.debug('@ peums' + peums);
        if(!peums.isEmpty()){
            
            for (PlatformEventUsageMetric peum: peums){
                ACFS_PlatformEventUsageMetric__c acfspeum = new ACFS_PlatformEventUsageMetric__c();
                acfspeum.Name = peum.Name;
                acfspeum.StartDate__c = peum.StartDate;
                acfspeum.EndDate__c = peum.EndDate;
                acfspeum.Value__c = peum.Value;
                toUpdate.add(acfspeum);
            }
        }
        return toUpdate;
    }

}