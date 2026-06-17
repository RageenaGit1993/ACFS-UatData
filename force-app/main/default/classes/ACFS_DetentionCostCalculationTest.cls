@IsTest
private class  ACFS_DetentionCostCalculationTest {

    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);

        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,1);

        ACFS_Address__c port =  ACFS_TestService.createPort('AUFRE');

        Set<id> containerIds = new Set<Id>();
        for(ACFS_Container__c conRec : containerRecs){
        	containerIds.add(containerRecs[0].Id);
        }

        ACFS_Standard_Shipping_Line__c shippingLine = new ACFS_Standard_Shipping_Line__c();
        shippingLine.Name = 'TBA';
        shippingLine.Default_Free_Days__c = 7;
        shippingLine.Free_Days_Start_Date__c = 'DISCHARGED FROM VESSEL';
        shippingLine.X40RF_Default_Free_Days__c = 7;

        insert shippingLine;

        ACFS_Detention_Rate_Card__c newRateCard = new ACFS_Detention_Rate_Card__c();
        newRateCard.Free_Days_Start_Date__c = 'GATE OUT FROM WHARF';
        newRateCard.Type__c = 'Shipping Line Default';
        newRateCard.Standard_Shipping_Line__c = shippingLine.Id;
        newRateCard.Cargo_Type__c = 'DRY';
        newRateCard.Equipment_Code__c = '40';
        newRateCard.Destination_Port_Locode__c = 'AUFRE';
        newRateCard.Destination_Free_Days_Detention__c = 7 ;
        newRateCard.Tier_1_Description__c = '8' ;
        newRateCard.Tier_1_Day_End__c = 10;
        newRateCard.Tier_1_Rate__c = 100;
        newRateCard.Tier_2_Description__c = '11' ;
        newRateCard.Tier_2_Day_End__c = 12;
        newRateCard.Tier_2_Rate__c = 200;
        newRateCard.Tier_3_Description__c = '13' ;
        newRateCard.Tier_3_Day_End__c = 15;
        newRateCard.Tier_3_Rate__c = 150;
        newRateCard.Tier_4_Description__c = '16' ;
        newRateCard.Tier_4_Day_End__c = null;
        newRateCard.Tier_4_Rate__c = 200;

        insert newRateCard;

        Account acc = new Account (id = testAccs[0].Id, CC_Branch_Code__c = 'FR');
        update acc;

        System.debug(' **** ACFS_Container__c --> **** '+ [Select Customer__r.CC_Branch_Code__c, Port__r.CC_Branch_Code__c from ACFS_Container__c where Id = :containerRecs[0].Id]);

        List<ACFS_Container__c> containerList = [select id,Container_Event_Summary__c from ACFS_Container__c];
        System.debug('cesList'+containerList);   
        ACFS_Container_Event_Summary__c cvs = new ACFS_Container_Event_Summary__c(Id=containerList.get(0).Container_Event_Summary__c,
                                                                                  TruckID__c='AP227',Container_Location__c = 'en route to Delivery Location',
                                                                                  Truck_ETA_Calc_Reference__c=true, Container_collected_from_wharf_Date__c = Date.today().addDays(-20),Activity_Update_Latest__c = SYSTEM.today());        
        
        insert cvs;
   
        ACFS_Container__c container = new ACFS_Container__c();
        container.Id = containerRecs[0].Id;
        //container.Billing_Party__c = acc.Id;
        container.Standard_Shipping_Line__c = shippingLine.Id;
        container.Detention_Rate_Card_Type__c = 'Shipping Line Default';
        container.Cargo_Type__c = 'GEN';
        container.Type_Size__c = '40HR';
        container.Port__c = port.Id;
        container.Container_Event_Summary__c = cvs.Id;
        update container;
        
    }

    @isTest static void executeBatchJobTest() {
        Test.startTest();  
           //Database.executeBatch(new ACFS_DetentionCostCalculationBatchJob(),50);
           ACFS_DetentionCostCalculationScheduler.run(true);  
        Test.stopTest();
    }
}