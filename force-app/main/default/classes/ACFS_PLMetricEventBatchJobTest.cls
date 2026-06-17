/**
* @description       : Test class for ACFS_EdoContainerService
* @author            : TQDev
* @group             : 
* @last modified on  : 01-02-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                            Modification
* 1.0   01-02-2021   TQDev                             Initial Version
**/
@IsTest
public class ACFS_PLMetricEventBatchJobTest {
    
    @isTest 
    static void ACFS_PlatformEventUsageMetricBatchJobTest() {
        Test.startTest();
        Database.executeBatch(new ACFS_PlatformEventUsageMetricBatchJob());
        Test.stopTest();
    }
    
    @isTest 
    static void updatePlatformEventUsageMetric() {
        PlatformEventUsageMetric metric = new PlatformEventUsageMetric();
        
        List<PlatformEventUsageMetric> listofPL = new List<PlatformEventUsageMetric>();
        listofPL.add(metric);
        
        ACFS_PlatformEventUsageMetricService.updatePlatformEventUsageMetric(listofPL);
    }
    
}