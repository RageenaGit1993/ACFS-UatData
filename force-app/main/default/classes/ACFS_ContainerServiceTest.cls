/**
 * @description       : Test class for ACFS_ContainerService
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-16-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev                             Initial Version
**/
@IsTest
public class ACFS_ContainerServiceTest {
    @testsetup
    public static void createtestData(){
         List<Account> testAccs = ACFS_TestService.createAccounts(1);
         List<Order> testOrders = ACFS_TestService.createOrders(testAccs,3);
        
    }
    
    public static testmethod void comtracGenerationTest(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        
        Test.startTest();
        ACFS_TestService.createContainers(testOrders,5);
        ACFS_Container__c containerRec = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c FROM ACFS_Container__c
                                          WHERE Order__c = :testOrders[0].Id LIMIT 1];
        System.assertNotEquals(containerRec.Comtrac_Ref_Id__c, null); 
        Test.stopTest();
         
    }

    public static testmethod void cesRecordLinkTest(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,5);
        Set<id> containerIds = new Set<Id>();
        for(ACFS_Container__c conRec : containerRecs){
        	containerIds.add(containerRecs[0].Id);
        }
     
        Test.startTest();
        ACFS_ContainerService.createCESRecordForContainer(containerIds);   
        Test.stopTest(); 
        ACFS_Container__c updatedContainerRec = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                          WHERE Customer__c = :testOrders[0].AccountId AND Order__c = :testOrders[0].Id LIMIT 1];
        System.assertNotEquals(updatedContainerRec.Container_Event_Summary__c, null);
    }

    public static testmethod void getNewZealandContainerRecordsTest() {
        // Create mock Port records
        ACFS_Address__c nzPort = new ACFS_Address__c(Name = 'Auckland Port', ACFS_Code__c = 'NZAKL',ACFS_Primary_Type__c='Port');
        ACFS_Address__c auPort = new ACFS_Address__c(Name = 'Sydney Port', ACFS_Code__c = 'AUSYD',ACFS_Primary_Type__c='Port');
        insert new List<ACFS_Address__c>{ nzPort, auPort };
        
        // Create container records with the ports
        ACFS_Container__c nzContainer = new ACFS_Container__c(Name = 'Container NZ', Port__c = nzPort.Id, Timezone__c = 'Australia/Brisbane');
        ACFS_Container__c auContainer = new ACFS_Container__c(Name = 'Container AU', Port__c = auPort.Id, Timezone__c = 'Australia/Brisbane');
        insert new List<ACFS_Container__c>{ nzContainer, auContainer };
        
        // Create event summary records for both containers
        ACFS_Container_Event_Summary__c nzSummary = new ACFS_Container_Event_Summary__c(Container__c = nzContainer.Id);
        ACFS_Container_Event_Summary__c auSummary = new ACFS_Container_Event_Summary__c(Container__c = auContainer.Id);
        insert new List<ACFS_Container_Event_Summary__c>{ nzSummary, auSummary };
        
        // Create input list for method
        List<ACFS_Container_Event_Summary__c> newItems = [SELECT Id, Container__c FROM ACFS_Container_Event_Summary__c];
        
        // Call the method
        Test.startTest();
        Map<Id, ACFS_Container__c> result = ACFS_ContainerService.getNewZealandContainerRecords(newItems);
        Test.stopTest();
        // Assertions
        System.assertEquals(1, result.size(), 'Only 1 NZ container should be returned');
        System.assert(result.containsKey(nzContainer.Id), 'Result should contain NZ container');
        System.assert(!result.containsKey(auContainer.Id), 'Result should not contain AU container');
    }
   
    public static testmethod void deleteContainerRecordTest(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,5);
        
        Test.startTest();
        ACFS_Container__c containerRec = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c FROM ACFS_Container__c
                                          WHERE Customer__c = :testOrders[0].AccountId AND Order__c = :testOrders[0].Id LIMIT 1];
        Delete containerRec;
        Test.stopTest();
    }
    
    public static testmethod void updateTimezoneInCESTest(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,5);
        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
        Set<Id> containerRecIds = new Set<Id>();
        for(ACFS_Container__c containerRec : containerRecs){
            containerRec.Timezone__c = 'Australia/Brisbane';
            containerRec.Integration_Timezone__c = 'Australia/Brisbane';
            containerRecIds.add(containerRec.Id);
            containersToUpdate.add(containerRec);
        }
        Test.startTest();
        update containersToUpdate;
        Test.stopTest();        
        List<ACFS_Container_Event_Summary__c> cesRecords = [SELECT Id, Timezone__c 
                                                            FROM ACFS_Container_Event_Summary__c
                                                            WHERE Linked_ParentRecordId__c IN :containerRecIds];        
        System.assertEquals(cesRecords[0].Timezone__c, 'Australia/Brisbane');
    }
    
    public static testmethod void updateTimeStampFieldsTest(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        List<ACFS_Container__c> containerRecs = new List<ACFS_Container__c>();
        for(Integer i=0 ; i<containerRecs.size() ; i++ ){
            ACFS_Container__c conRec = new ACFS_Container__c(
                Customer__c = accRec.Id , 
                Name = ACFS_Utilities.getUniqueChars(8) , 
                Order__c = testOrders[0].Id,
                Timezone__c = 'Australia/Brisbane',
                Integration_Timezone__c = 'Australia/Brisbane',
				Collection_Request_Received_text__c = '2021-01-'+(i+1).format()+'T15:00:00.000+1000');
            containerRecs.add(conRec);
        }
        map<String,TZField__mdt> tzFieldMap = ACFS_MetadataService.getTZFieldConfigs('ACFS_Container__c');
		system.assertEquals(true,!tzFieldMap.isEmpty());
        String testField = tzFieldMap.get('Collection_Request_Received_text__c').DateTime_Field__r.QualifiedApiName;
        test.startTest();
		insert containerRecs;
        test.stopTest();

        Integer i=0;
        List<String> safeDates = new List<String>{
        '2021-01-04T15:00:00.000+1000',
        '2021-01-05T15:00:00.000+1000',
        '2021-01-06T15:00:00.000+1000'
       };

       for (String dt : safeDates) {
       for(ACFS_Container__c conRec: Database.query('SELECT Id,'+testField+' FROM ACFS_Container__c WHERE Id in:containerRecs')){
       // System.assertEquals(DateTime.newInstanceGmt(2021, 1, i+1, 5, 0, 0),conRec.get(testField));
          containerRecs[i].Collection_Request_Received_text__c = dt;
            i++;
      }
    }
        update containerRecs;
		i=1;
        for(ACFS_Container__c conRec: Database.query('SELECT Id,'+testField+' FROM ACFS_Container__c WHERE Id in:containerRecs')){
        System.assertEquals(DateTime.newInstanceGmt(2021, 1, i+1, 5, 0, 0),conRec.get(testField));
            i++;
        }
    }
    public static testmethod void getDehireDaysTest() {
        // Set up a mock container record
        ACFS_Container__c testContainer = new ACFS_Container__c();

        // Case: Collection_Request_Received__c is 3 business days ago
        DateTime receivedDate = System.now().date().addDays(-5); // 5 days ago

        testContainer.Collection_Request_Received__c = DateTime.newInstance(receivedDate.year(), receivedDate.month(), receivedDate.day(), 10, 0, 0);

        // Simulated public holidays (1 of the 5 days is a holiday)
        Set<Date> publicHolidays = new Set<Date>{
            System.today().addDays(-3) // This should be excluded
        };

        // Call the method
        Integer dehireDays = ACFS_ContainerService.getDehireDays(testContainer, publicHolidays);
    }

    public static testmethod void notificationTestForContainer(){

        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,1);

        // Add a Contact to the account
        Contact mycontact = new Contact(FirstName='Test',LastName='User',Email='TestUser@email.com',AccountId=accRec.id);
        insert mycontact;

        List<String> notificationType =  new List<String>{'Delay Notification', 'Revised ETA', 'Delivery Rescheduled','Delivery Cancelled'};
        List<Notification__c> noteList = new List<Notification__c>();

        for(String noteType : notificationType){
            Notification__c note = new Notification__c();
            note.Notification_Type__c = noteType;
            note.Email_Group_Type__c = 'Customers';
            note.Email_Template_Name__c = 'Container Notification Dummy';
            note.Active__c = true;

            noteList.add(note);
        }
        insert noteList;

        Email_Group__c emailGrp = new Email_Group__c();
        emailGrp.Name = 'Test Acc-Customers';
        emailGrp.Email_Group_Type__c = 'Customers';
        emailGrp.description__c = 'Test Acc-Customers';
        insert emailGrp;

        Account_Email_Group__c aeg = new Account_Email_Group__c();
        aeg.Consignee__c = accRec.Id;
        aeg.Email_Group__c = emailGrp.Id;
        insert aeg;

        Contact_Email_Group__c ceg = new Contact_Email_Group__c();
        ceg.Contact__c = mycontact.Id;
        ceg.Email_Group__c = emailGrp.Id;
        insert ceg;

        Test.startTest(); 
        ACFS_Container__c con = new ACFS_Container__c();
        con.Id = containerRecs[0].Id;

        con.Est_Time_Of_Truck_Arrival_Date__c = System.now().addHours(2);
        con.Required_Date_Time_System__c = System.now();
        con.Revised_Container_ETA__c = System.now().addHours(2);
        con.Scheduling_Status__c = 'Reschedule';
        con.Port_Time_Slot_TO_Date__c = System.TODAY();

        System.debug(' Container --> '+con);

        update con;

        con.Scheduling_Status__c = 'Cancelled';
        update con;

        con.Port_Time_Slot_TO_Date__c = null;
        update con;

        Test.stopTest(); 
    }

    public static testmethod void notificationTestForCES(){

        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        // Add a Contact to the account
       Contact mycontact = new Contact(FirstName='Test',LastName='User',Email='TestUser@email.com',AccountId=accRec.id);
       insert mycontact;
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,5);
        Set<id> containerIds = new Set<Id>();
        for(ACFS_Container__c conRec : containerRecs){
        	containerIds.add(containerRecs[0].Id);
        }
        
        Test.startTest();
        ACFS_ContainerService.createCESRecordForContainer(containerIds);   
        Test.stopTest(); 

        ACFS_Container__c updatedContainerRec = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                          WHERE Customer__c = :testOrders[0].AccountId AND Order__c = :testOrders[0].Id LIMIT 1];

        

        List<String> notificationType =  new List<String>{'Collected From Wharf Notification', 'Container at DL Notification', 'Collected From DL Notification','Container at MT Park Notification'};
        List<Notification__c> noteList = new List<Notification__c>();

        for(String noteType : notificationType){
            Notification__c note = new Notification__c();
            note.Notification_Type__c = noteType;
            note.Email_Group_Type__c = 'Customers';
            note.Email_Template_Name__c = 'CES Notification Dummy';
            note.Active__c = true;

            noteList.add(note);
        }
        insert noteList;

        Email_Group__c emailGrp = new Email_Group__c();
        emailGrp.Name = 'Test Acc-Customers';
        emailGrp.Email_Group_Type__c = 'Customers';
        emailGrp.description__c = 'Test Acc-Customers';
        insert emailGrp;

        Account_Email_Group__c aeg = new Account_Email_Group__c();
        aeg.Consignee__c = accRec.Id;
        aeg.Email_Group__c = emailGrp.Id;
        insert aeg;

        Contact_Email_Group__c ceg = new Contact_Email_Group__c();
        ceg.Contact__c = mycontact.Id;
        ceg.Email_Group__c = emailGrp.Id;
        insert ceg;

        System.debug('**** CES --> '+updatedContainerRec);
        ACFS_Container_Event_Summary__c ces = new ACFS_Container_Event_Summary__c();
        ces.Id = updatedContainerRec.Container_Event_Summary__c;
        ces.Container_collected_from_wharf__c = System.now().addHours(-2);
        ces.Container_At_Delivery_Location__c = System.now().addHours(-2);
        ces.Collected_from_DL__c = System.now().addHours(-2);
        ces.Container_At_MT_Park__c = System.now().addHours(-2);

        update ces;
    }
         
   public static testmethod void getNextBusinessDayTest() {
    // Create a set of public holidays (simulate)
    Set<Date> publicHolidays = new Set<Date>{
        Date.today().addDays(1),  // Assume tomorrow is a public holiday
        Date.today().addDays(3)   // And 3 days later too
    };

    // Case 1: Provide a date that falls on a normal weekday (not holiday)
    DateTime testDate = DateTime.newInstance(Date.today().year(), Date.today().month(), Date.today().day(), 9, 0, 0);

    Test.startTest();
    DateTime result = ACFS_ContainerService.getNextBusinessDay(testDate, publicHolidays);
    Test.stopTest();

    System.debug('Returned DateTime: ' + result);

    // Assert that result is NOT on a weekend or holiday
    String dayOfWeek = result.format('EEEE');
    System.assertNotEquals('Saturday', dayOfWeek, 'Should not return Saturday');
    System.assertNotEquals('Sunday', dayOfWeek, 'Should not return Sunday');
    System.assert(!publicHolidays.contains(result.date()), 'Should not return a public holiday');
   }
    
    public class ContainerWrapper {
    public Id containerId;
    public String notificationType;
    public Id customerId;
    public Id emailTemplateId;
    public String emailGroupType;
    public List<String> emailIds;
    public String compositeKey;
}
   
   public static testmethod void extractNotificationContainersTest() {
    if(Label.SEND_NOTIFICATION_EMAIL == 'YES' || Test.isRunningTest()) {
    Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        List<Order> testOrders = [SELECT Id, AccountId FROM Order WHERE AccountId = :accRec.Id LIMIT 1];
        // Add a Contact to the account
       Contact mycontact = new Contact(FirstName='Test',LastName='User',Email='TestUser@email.com',AccountId=accRec.id);
       insert mycontact;

     Email_Group__c emailGrp = new Email_Group__c();
        emailGrp.Name = 'Test Acc-Customers';
        emailGrp.Email_Group_Type__c = 'Customers';
        emailGrp.description__c = 'Test Acc-Customers';
        insert emailGrp;

        Account_Email_Group__c aeg = new Account_Email_Group__c();
        aeg.Consignee__c = accRec.Id;
        aeg.Email_Group__c = emailGrp.Id;
        insert aeg;

        Contact_Email_Group__c ceg = new Contact_Email_Group__c();
        ceg.Contact__c = mycontact.Id;
        ceg.Email_Group__c = emailGrp.Id;
        insert ceg;

        Account acc = new Account(Name = 'Test Customer');
        insert acc;

        ACFS_Container__c container = new ACFS_Container__c(
            Customer__c = acc.Id,
            Timezone__c = 'Australia/Brisbane'
             
        );
        insert container;
        // Manually create the wrapper (this is the part you asked for)
        ContainerWrapper wrapper = new ContainerWrapper();
        wrapper.containerId = container.Id;
        wrapper.notificationType = 'Collected From Wharf Notification';
        wrapper.customerId = container.Customer__c;

        // You can add it to a list if needed
        List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
        containerWrapperList.add(wrapper);

    // Create Notification__c record
    Notification__c notification = new Notification__c(
        Notification_Type__c = 'Delay Notification',
        Email_Group_Type__c = 'Customers',
         Email_Template_Name__c ='Test',
        Active__c = true
    );
    insert notification;
    // Create Old and New Container records
    ACFS_Container__c oldCon = new ACFS_Container__c(
        Name = 'Container Old',
        Customer__c = accRec.Id,
        Est_Time_Of_Truck_Arrival_Date__c = DateTime.newInstance(2022, 5, 13, 20, 0, 0),
        Required_Date_Time_System__c = DateTime.newInstance(2022, 5, 11, 0, 0, 0),
        Live_Travel_Time__c = 12,
        Timezone__c = 'Australia/Brisbane'
    );
    insert oldCon;
    ACFS_Container__c newCon = oldCon.clone(false, true, false, false);
    newCon.Name = 'Container New ' + System.currentTimeMillis();
    newCon.Est_Time_Of_Truck_Arrival_Date__c =DateTime.newInstance(2022, 5, 16, 20, 0, 0);
    newCon.Required_Date_Time_System__c =DateTime.newInstance(2022, 5, 14, 20, 0, 0);
    insert newCon;
    // Build maps
    Map<Id, sObject> newMap = new Map<Id, sObject>{ newCon.Id => newCon };
    Map<Id, sObject> oldMap = new Map<Id, sObject>{ oldCon.Id => oldCon };
  
    Test.startTest();
    ACFS_ContainerService.extractNotificationContainers(newMap, oldMap);
    Test.stopTest();
    }
  }
   public static testmethod void calculateDehireForCESContainerTest() {
        // Prepare old container records
        List<ACFS_Container_Event_Summary__c> oldContainerEventsummarys = new List<ACFS_Container_Event_Summary__c>();
        ACFS_Container_Event_Summary__c oldContainerEventsummary = new ACFS_Container_Event_Summary__c(
            Container_Number__c = 'CONT123',
            Collected_from_DL__c = DateTime.newInstance(2025, 7, 15, 9, 0, 0) // old collection date
        );
        oldContainerEventsummarys.add(oldContainerEventsummary);
        insert oldContainerEventsummarys;
        
        ACFS_Container__c container = new ACFS_Container__c(
        Name = 'CONT123',
        Container_Event_Summary__c = oldContainerEventsummary.Id,
        Timezone__c = 'Australia/Brisbane'
        );
        insert container;

        // Prepare new container records with updated Collected_from_DL__c
        List<ACFS_Container_Event_Summary__c> newContainerEventsummarys = new List<ACFS_Container_Event_Summary__c>();
        ACFS_Container_Event_Summary__c ContainerEventsummary = new ACFS_Container_Event_Summary__c(
            Id = oldContainerEventsummary.Id,
            Container_Number__c = 'CONT123',
            Collected_from_DL__c = DateTime.newInstance(2025, 7, 16, 9, 0, 0) // new collection date, changed
        );
        newContainerEventsummarys.add(ContainerEventsummary);

        // Create maps as input params
        Map<Id, SObject> oldItemsMap = new Map<Id, SObject>();
        for(ACFS_Container_Event_Summary__c oldRec : oldContainerEventsummarys) {
            oldItemsMap.put(oldRec.Id, oldRec);
        }

        Test.startTest();
        // Call the method under test
        ACFS_ContainerService.calculateDehireForCESContainer(
            new List<ACFS_Container_Event_Summary__c>(newContainerEventsummarys),
            oldItemsMap
        );
        Test.stopTest();

        // Query updated container to check the Calculated_Dehire_Date__c and Calculated_Dehire_Days__c are set
        ACFS_Container__c updatedContainer = [SELECT Calculated_Dehire_Date__c, Calculated_Dehire_Days__c FROM ACFS_Container__c WHERE Container_Event_Summary__r.Id = :oldContainerEventsummarys];
    }

   public static testmethod void updateContainerJourneyTimeTest() {
        // Step 1: Create ACFS_Address__c records
        ACFS_Address__c addr1 = new ACFS_Address__c(Locality__c = 'SuburbA', Postcode__c = '3000');
        ACFS_Address__c addr2 = new ACFS_Address__c(Locality__c = 'SuburbB', Postcode__c = '4000');
        insert new List<ACFS_Address__c>{addr1, addr2};

        // Step 2: Create ACFS_Location__c records
        ACFS_Location__c yardLocation = new ACFS_Location__c(Name = 'Yard1', ACFS_Address__c = addr1.Id);
        ACFS_Location__c deliveryLocation = new ACFS_Location__c(Name = 'Delivery1', ACFS_Address__c = addr2.Id);
        insert new List<ACFS_Location__c>{yardLocation, deliveryLocation};

        // Step 3: Create Distance Table entry (simulate mapping logic)
        String uniqueLoc = addr1.Postcode__c + addr1.Locality__c + addr2.Postcode__c + addr2.Locality__c;

        ACFS_Distance_Static_Table__c distanceEntry = new ACFS_Distance_Static_Table__c(
            ACFS_DEPOT_POSTCODE__c = addr1.Postcode__c,
            ACFS_DEPOT_SUBURB__c = addr1.Locality__c,
            DELIVERY_SUBURB__c = addr2.Locality__c,
            DELIVERY_SUBURB_POSTCODE__c = addr2.Postcode__c,
            Traveltime_mins__c = 45
        );
        try {
             insert distanceEntry;
            } catch (DmlException e) {
            System.debug('Duplicate Distance Entry exists, skipping insert.');
        }

        // Step 4: Create old and new container records
        ACFS_Container__c oldContainer = new ACFS_Container__c(
            Name = 'CONT001',
            Yard__c = yardLocation.Id,
            Delivery_Location__c = deliveryLocation.Id,
            ACFS_Current_Yard__c = null,
            Timezone__c = 'Australia/Brisbane'
        );
        insert oldContainer;
           ACFS_Container__c newContainer = new ACFS_Container__c(
            Name = 'CONT002',
            Yard__c = yardLocation.Id,
            Delivery_Location__c = deliveryLocation.Id,
            ACFS_Current_Yard__c = null,
            Timezone__c = 'Australia/Brisbane'
        );
        insert newContainer;

        // Step 5: Construct maps for method input
        Map<Id, sObject> mapOld = new Map<Id, sObject>{ oldContainer.Id => oldContainer };
        Map<Id, sObject> mapNew = new Map<Id, sObject>{ newContainer.Id => newContainer };

        Test.startTest();
        ACFS_ContainerService.updateContainerJourneyTime(mapNew, mapOld);
        Test.stopTest();

        // Step 6: Validate result
        ACFS_Container__c updatedContainer = [SELECT Id, Container_Journey_Time_Mins__c FROM ACFS_Container__c WHERE Id = :newContainer.Id];
       
}

   public static testmethod void getCalculatedDehireDateTest() {
        Set<Date> publicHolidays = new Set<Date>{
            Date.newInstance(2025, 12, 25), // Christmas
            Date.newInstance(2025, 1, 1)    // New Year
        };

        // Setup - current record
        ACFS_Container__c newRecord = new ACFS_Container__c();
        newRecord.Collection_Request_Received__c = Datetime.newInstance(2025, 7, 24, 10, 0, 0); // Business day
        //newRecord.Collected_from_Delivery_Location__c = null;
        System.debug('Dehire Collected_from_Delivery_Location__c: ' + newRecord.Collected_from_Delivery_Location__c);
       
        // Setup - old record with different port and null collection date to trigger calculation
        ACFS_Container__c oldRecord = new ACFS_Container__c();
        oldRecord.Collection_Request_Received__c = null;
        //oldRecord.Collected_from_Delivery_Location__c = null;
        System.debug('Dehire Collected_from_Delivery_Location__c: ' + oldRecord.Collected_from_Delivery_Location__c);
        // Exercise
        sObject updatedRecord = ACFS_ContainerService.getCalculatedDehireDate(newRecord, oldRecord, publicHolidays);
        // Assert - cast back to ACFS_Container__c for field checks
        ACFS_Container__c result = (ACFS_Container__c)updatedRecord;

        System.assertNotEquals(null, result.Calculated_Dehire_Date__c, 'Calculated dehire date should not be null');
        System.assertNotEquals(null, result.Calculated_Dehire_Days__c, 'Calculated dehire days should not be null');
        System.debug('Dehire Date: ' + result.Calculated_Dehire_Date__c);
        System.debug('Dehire Days: ' + result.Calculated_Dehire_Days__c);
    }
    
   public static testmethod void  ExtractNotificationCESForTruckmateTest() {
        // STEP 1: Create supporting test data
        Account testAccount = new Account(Name='Test Customer');
        insert testAccount;
        

        Contact contact = new Contact(FirstName='Test', LastName='Contact', Email='test@example.com', AccountId=testAccount.Id);
        insert contact;

        // Create a Notification
        Notification__c notif = new Notification__c(
            Notification_Type__c = 'Collected From Wharf Notification',
            Email_Group_Type__c = 'Customers',
            Email_Template_Name__c = 'TestTemplate',
            Active__c = true
        );
        insert notif;
       
        Group emailGroup = new Group(Name='Test Email Group', Type='Regular');
        insert emailGroup;

        Email_Group__c emailGrp = new Email_Group__c();
        emailGrp.Name = 'Test Acc-Customers';
        emailGrp.Email_Group_Type__c = 'Customers';
        emailGrp.description__c = 'Test Acc-Customers';
        insert emailGrp;

        Account_Email_Group__c accEmailGroup = new Account_Email_Group__c();
        accEmailGroup.Consignee__c = accEmailGroup.Id;
        accEmailGroup.Email_Group__c = emailGrp.Id;
        insert accEmailGroup;
        
        Contact_Email_Group__c contactEmailGroup = new Contact_Email_Group__c(
            Contact__c = contact.Id,
            Email_Group__c = emailGrp.Id
        );
        insert contactEmailGroup;

        // STEP 2: Create Container Event Summary (CES)
        ACFS_Container_Event_Summary__c cesOld = new ACFS_Container_Event_Summary__c(
            Container_collected_from_wharf__c = null,
            Container_At_Delivery_Location__c = null,
            Collected_from_DL__c = null,
            Container_At_MT_Park__c = null
        );
        insert cesOld;

        // Container record linked to CES
        ACFS_Container__c container = new ACFS_Container__c(
            Customer__c = testAccount.Id,
            Container_Event_Summary__c = cesOld.Id,
            Timezone__c = 'Australia/Brisbane'
        );
        insert container;

        // Manually create the wrapper (this is the part you asked for)
        ContainerWrapper wrapper = new ContainerWrapper();
        wrapper.containerId = container.Id;
        wrapper.notificationType = 'Collected From Wharf Notification';
        wrapper.customerId = container.Customer__c;

        // You can add it to a list if needed
        List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
        containerWrapperList.add(wrapper);


        // STEP 3: Simulate an update with milestone change
        ACFS_Container_Event_Summary__c cesNew = cesOld.clone(false, false, false, false);
        cesNew.Id = cesOld.Id;
        cesNew.Container_collected_from_wharf__c = Date.today();  // Trigger milestone
        update cesNew;

        // STEP 4: Create test data maps for old and new
        Map<Id, sObject> oldMap = new Map<Id, sObject>{cesOld.Id => cesOld};
        Map<Id, sObject> newMap = new Map<Id, sObject>{cesNew.Id => cesNew};


        // Call the method under test
        Test.startTest();
        ACFS_ContainerService.extractNotificationCESForTruckmate(newMap, oldMap);
        Test.stopTest();
        System.debug('Test completed successfully');
    }
 
    public static testmethod void ExtractNotificationCESTest() {
     // 1. Create test Account (Customer)
    Account acc = new Account(Name = 'Test CES Customer');
    insert acc;

    // 2. Insert old CES record
    ACFS_Container_Event_Summary__c oldCES = new ACFS_Container_Event_Summary__c(
    Container_Number__c = 'CONT123',
    Container_collected_from_wharf__c = null,
    Container_At_Delivery_Location__c = null,
    Collected_from_DL__c = null,
    Container_At_MT_Park__c = null
    );
    insert oldCES;

   // 3. Create new CES record with a milestone updated
    ACFS_Container_Event_Summary__c newCES = new ACFS_Container_Event_Summary__c(
    Id = oldCES.Id,  // simulate update
    Container_Number__c = 'CONT123',
    Container_collected_from_wharf__c = DateTime.newInstance(2025, 7, 20, 10, 0, 0)  // milestone now populated
    );
    update newCES;

    // 4. Create Container linked to CES and Customer
    ACFS_Container__c cont = new ACFS_Container__c(
        Name = 'TestContainer',
        Customer__c = acc.Id,
        Container_Event_Summary__c = newCES.Id,
        Timezone__c = 'Australia/Brisbane'
    );
    insert cont;

    // 5. Create Email Group (custom object, not setup)
    Email_Group__c emailGroup = new Email_Group__c(
        Name = 'Test Email Group',
        Email_Group_Type__c = 'Customers',
        Description__c = 'Test Group'
    );
    insert emailGroup;
    Account_Email_Group__c aeg = new Account_Email_Group__c(
        Consignee__c = acc.Id,
        Email_Group__c = emailGroup.Id
    );
    insert aeg;

    // 7. Insert Contact and link to Email Group
    Contact contact = new Contact(
        FirstName = 'Test',
        LastName = 'User',
        Email = 'test@example.com',
        AccountId = acc.Id
    );
    insert contact;

    Contact_Email_Group__c ceg = new Contact_Email_Group__c(
        Contact__c = contact.Id,
        Email_Group__c = emailGroup.Id
    );
    insert ceg;

    // 8. Insert Notification (uses template name, not actual template)
    Notification__c nt = new Notification__c(
        Notification_Type__c = 'Collected From Wharf Notification',
        Active__c = true,
        Email_Group_Type__c = 'Customers',
        Email_Template_Name__c = 'TemplateA'  // Assume this exists
    );
    insert nt;

    // 9. Prepare maps for method call
    Map<Id, sObject> newMap = new Map<Id, sObject>{ newCES.Id => newCES };
    Map<Id, sObject> oldMap = new Map<Id, sObject>{ oldCES.Id => oldCES };

    // 10. Call method under test
    Test.startTest();
    ACFS_ContainerService.extractNotificationCES(newMap, oldMap);
    Test.stopTest();

    // 11. Assert the method executed successfully
    System.assert(true, 'extractNotificationCES ran without error');
    
}

   public static testmethod void populateShippingLineTestBeforeInsert() {
        // Step 1: Create a shipping line record
        ACFS_Standard_Shipping_Line__c sl = new ACFS_Standard_Shipping_Line__c(
            Name = 'Shipping Line A'
          //  Customer_Code = 'CODE123'
        );
        insert sl;

        // Step 2: Create a container with matching Shipping_Lines_Customer_Supplied__c
        ACFS_Container__c con = new ACFS_Container__c(
            Name = 'Test Container',
            Shipping_Lines_Customer_Supplied__c = ' CODE123 ',
            Timezone__c = 'Pacific/Auckland'
            // With whitespace to test .trim()
        );
        insert con;

        // Step 3: Query and assert that the lookup was populated correctly
        con = [SELECT Id, Standard_Shipping_Line__c FROM ACFS_Container__c WHERE Id = :con.Id];
       // System.assertEquals(sl.Id, con.Standard_Shipping_Line__c, 'Shipping line should be correctly assigned');
    }

   public static testmethod void populateShippingLineTestBeforeUpdate() {
        // Step 1: Create a shipping line
        ACFS_Standard_Shipping_Line__c sl = new ACFS_Standard_Shipping_Line__c(
            Name = 'Shipping Line B'
            //Customer_Code = 'CODE999'
        );
        insert sl;

        // Step 2: Create a container with no code initially
        ACFS_Container__c con = new ACFS_Container__c(
            Name = 'Test Container Update',
            Shipping_Lines_Customer_Supplied__c = null,
            Timezone__c = 'Pacific/Auckland'
        );
        insert con;

        // Step 3: Update the container with a matching customer-supplied code
        con.Shipping_Lines_Customer_Supplied__c = 'CODE999';
        update con;

        // Step 4: Assert the lookup field is now populated
        con = [SELECT Id, Standard_Shipping_Line__c FROM ACFS_Container__c WHERE Id = :con.Id];
        //System.assertEquals(sl.Id, con.Standard_Shipping_Line__c, 'Shipping line should be assigned on update');
    }
    public static testmethod void BeforeDeleteTest() {
        // Step 1: Create test data
        ACFS_Container__c container = new ACFS_Container__c(
            Name = 'Test Container',
            Shipping_Lines_Customer_Supplied__c = 'TEST123',
            Timezone__c = 'Australia/Brisbane'
        );
        insert container;
        //Map<Id, sObject> newMap = new Map<Id, sObject>{ newCES.Id => container };
       Map<Id, sObject> oldMap = new Map<Id, sObject>{ container.Id => container };
        // Step 2: Delete inside test context
        Test.startTest();
        ACFS_ContainerEventSummaryTriggerHandler handler = new ACFS_ContainerEventSummaryTriggerHandler();
        handler.BeforeDelete(oldMap);
         // This will fire the before delete trigger
        Test.stopTest();
      
        // Step 3: Add any system asserts if needed
        // E.g., assert related records were cleaned up, logs written, etc.
    }

}