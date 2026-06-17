/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_VesselScheduleVBSTest
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   02-02-2022   TQDev   							Initial Version

**/
@IsTest
public class ACFS_VesselScheduleVBSTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainersImport = ACFS_TestService.createContainers(testOrders,2);
        List<ACFS_Container__c> testContainersExport = ACFS_TestService.createContainers(testOrders,2);
        Vessel_Schedule__c vs = new Vessel_Schedule__c();
        String hack = '-';
        vs.UN_Loc_Code__c = hack;
        vs.Ship_Operator_Voyage_In__c = hack;
        vs.Lloyds_ID__c = hack;
        vs.Terminal_ID__c = 'DPWARE';
        vs.ETA__c = System.today().addDays(2);
        insert vs;   
        
        ACFS_Location__c loc = new ACFS_Location__c();
        loc.X1Stop_Codes__c = 'DPWARE';
        loc.Name = 'DPWARE';
        insert loc; 
		
        Integer i = 0;        
        for(ACFS_Container__c container:testContainersImport ){
            container.Vessel_Schedule__c = vs.id;
            container.Job_Type__c = 'Import';
            container.Type_Size__c = (i==0)?'20GP':'40GP';
            i++;
        }
        System.debug(Database.update(testContainersImport, false));
        
        i = 0;        
        for(ACFS_Container__c container:testContainersExport ){
            container.Vessel_Schedule__c = vs.id;
            container.Job_Type__c = 'Export';
            container.Type_Size__c = (i==0)?'20GP':'40GP';
            i++;
        }       
        System.debug(Database.update(testContainersExport, false));
        
    }
    @isTest 
    static void ACFS_VesselScheduleVBSSchedulerTest() {
        Test.startTest();
        ACFS_VesselScheduleVBSScheduler.run(true);  
        Test.stopTest();
    }
    
    @isTest 
    static void ACFS_VesselScheduleVBSDailySchedulerTest() {
        Test.startTest();
        ACFS_VesselScheduleVBSDailyScheduler.run(true);  
        Test.stopTest();
    }
}