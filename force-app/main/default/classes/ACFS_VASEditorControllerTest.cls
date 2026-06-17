@isTest
public class ACFS_VASEditorControllerTest {
    
    @isTest 
    static void getChargeCodesTest(){

        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainersImport = ACFS_TestService.createContainers(testOrders,1);

        VAS__c vasRec = new VAS__c();
        vasRec.Charge_Code__c = 'DAFFHOLD';
        vasRec.Container__c = testContainersImport[0].Id;
        vasRec.Remarks__c = 'Test Remarks';
        insert vasRec;

        Test.startTest();
        ACFS_VASEditorController.getChargeCodes(testContainersImport[0].Id);
        Test.stopTest();

    }
}