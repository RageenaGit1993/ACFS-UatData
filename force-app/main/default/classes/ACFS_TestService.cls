/**
 * @description       : Test Data Setup service clas
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 27-11-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   27-11-2020   TQDev   Initial Version
**/
@IsTest
public class ACFS_TestService {
	
    //Create Bulk Accounts
    public static List<Account> createAccounts(Integer numAccts){
       	String CusRecTypeId= [select Id from RecordType where (DeveloperName=:ACFS_Constants.CUSTOMERRECORDTYPE) and (SobjectType=:ACFS_Constants.SACCOUNT)].Id;

        List<Account> accts = new List<Account>();
        for(Integer i=0; i<numAccts; i++){
            Account acc = new Account(Name = 'Test Acc' + i , CC_Customer_Code__c = 'testCode' + i, RecordTypeId = CusRecTypeId);
            accts.add(acc);
        }
        insert accts;
        return accts;
    }

    //Create Bulk Orders
	public static List<Order> createOrders(List<Account> accountRecs , Integer numOrders){
        List<Order> orderRecs = new List<Order>();
        for(Account accRec : accountRecs){
            for(Integer i=0 ; i<numOrders ; i++ ){
            	Order orderRec = new Order(AccountId = accRec.Id , Customer_Ref__c = 'testRef' + i + accRec.CC_Customer_Code__c,EffectiveDate = system.today(), Status = 'Draft' );
            	orderRecs.add(orderRec);
            }
        }
        insert orderRecs;
        return orderRecs;
    } 
    
    //Create Bulk Containers
    public static List<ACFS_Container__c> createContainers(List<Order> orderRecs, Integer numContainers){
        List<ACFS_Container__c> containerRecs = new List<ACFS_Container__c>();
        
        for(Order orderRec : orderRecs){
            for(Integer i=0 ; i<numContainers ; i++ ){
                ACFS_Container__c conRec = new ACFS_Container__c(Customer__c = orderRec.AccountId , Name = ACFS_Utilities.getUniqueChars(8) , Order__c = orderRec.Id, Job_Type__c = 'Import', Timezone__c = 'Australia/Brisbane');
                containerRecs.add(conRec);
            }
        }
        insert containerRecs;
        return containerRecs;
    } 
    
    //Update container event summary records with container key
    public static void updateContainerKey(List<ACFS_Container__c> conRecs){
        Set<Id> containerIds = new Set<Id>();
        Set<Id> eventSummaryIds = new Set<Id>();
        List<ACFS_Container__c> toUpdateContainers = new List<ACFS_Container__c>();
        for(ACFS_Container__c conRec : conRecs){
        	containerIds.add(conRec.Id);
        }
        Map<Id,ACFS_Container__c> containerRecs = new Map<Id,ACFS_Container__c>([SELECT Id, CC_Container_Key__c, Container_Event_Summary__c
                                                   FROM ACFS_Container__c
                                                   WHERE Id IN :containerIds]);
        for(ACFS_Container__c containerRec : containerRecs.values()){
			containerRec.CC_Container_Key__c = ACFS_Utilities.getUniqueChars(8);
            toUpdateContainers.add(containerRec);
        }
        update toUpdatecontainers;
    }
        
    //Create Bulk Containers with Delivery Location
    public static List<ACFS_Container__c> createContainersWithDeliveryLocation(List<Order> orderRecs, Integer numContainers, ACFS_Location__c deliLocation){
        List<ACFS_Container__c> containerRecs = new List<ACFS_Container__c>();
        ACFS_Address__c port =  ACFS_TestService.createPort('AUFRE');
        for(Order orderRec : orderRecs){
            for(Integer i=0 ; i<numContainers ; i++ ){
                ACFS_Container__c conRec = new ACFS_Container__c(Customer__c = orderRec.AccountId , Name = ACFS_Utilities.getUniqueChars(8) , Order__c = orderRec.Id, Delivery_Location__c = deliLocation.Id );
                conRec.Port__c = port.Id;
                containerRecs.add(conRec);
            }
        }
        insert containerRecs;
        return containerRecs;
    }
    
    //Creates Bulk Pre-Order
    public static List<Preorder__c> createPreOrders(Integer numPreorders){
        List<Preorder__c> preorderRecs = new List<Preorder__c>();
        for(Integer i=0; i<numPreorders; i++){
            Preorder__c preRec = new Preorder__c(Customer_Name__c = 'preOrderAcc' + i , Container_Number__c = 'preOrderCon' + i, Customer_Order_Reference__c = 'preOrderRef' + i);
            preRec.Final_Port__c = 'AUFRE';
			preorderRecs.add(preRec);
            
        }
        insert preorderRecs;
        return preorderRecs;
    }
    
    
    //Creates Bulk Staging Order
    public static List<Staging_Order__c> createStagingOrders(Integer numberStaging){
        List<Staging_Order__c> stagingOrderRecs = new List<Staging_Order__c>();
        for(Integer i=0; i<numberStaging; i++){
            Staging_Order__c stgOrder = new Staging_Order__c(Customer_Order_Reference__c = 'stagingOrderRef'+i , Customer_Id__c = 'stagingOrderCode' + i);
        	stagingOrderRecs.add(stgOrder);
        }
        insert stagingOrderRecs;
        return stagingOrderRecs;
    }
    
    //Creates Staging Containers
    public static List<Staging_Container__c> createStagingContainers(List<Staging_Order__c> stgOrds ,Integer numStgCon){
        List<Staging_Container__c> stagingCons = new List<Staging_Container__c>();
        for(Staging_Order__c stgorderRec : stgOrds){
            for(Integer i=0 ; i<numStgCon ; i++ ){
                Staging_Container__c stgconRec = new Staging_Container__c(Staging_Order__c = stgorderRec.Id , Container_No__c = ACFS_Utilities.getUniqueChars(8));
                stgconRec.Discharge_Port__c = 'AUFRE';
                stagingCons.add(stgconRec);
            }
        }
        insert stagingCons;
        return stagingCons;
    }
    
    //Creates Bulk EDO Order
    public static List<	ACFS_EDO__c> createEDOOrders(Integer numberEDOOrders){
        List<ACFS_EDO__c> edoOrderRecs = new List<	ACFS_EDO__c>();
        for(Integer i=0; i<numberEDOOrders; i++){
            ACFS_EDO__c edoOrder = new ACFS_EDO__c(From_Address__c = 'fromAddress'+i , To_Address__c = 'toAddress' + i, Email_Date_Time_Received__c = System.Today());
        	edoOrderRecs.add(edoOrder);
        }
        insert edoOrderRecs;
        return edoOrderRecs;
    }
        
    //Creates an Account
    public static Account createAccount() {
        Account testAccount = new Account();
        testAccount.Name = 'Test Acc';
        testAccount.CC_Customer_Code__c = 'testCode';
        insert testAccount;
        return testAccount;
    }
    
    //Creates an Order
    public static Order createOrder(Id accountId){
        Order testOrder = new Order();
        testOrder.AccountId = accountId;
        testOrder.Name = 'Test Order';
        testOrder.Customer_Ref__c = 'testRef';
        testOrder.EffectiveDate = System.today();
        testOrder.Status = 'Draft';
        insert testOrder;
        return testOrder;
    }
    
    //Creates Container
    public static ACFS_Container__c createContainer(Id orderId, Id accountId){
        ACFS_Container__c testContainer = new ACFS_Container__c();
        testContainer.Customer__c = accountId;
        testContainer.Name = 'testContainerNo';
        testContainer.Order__c = orderId;
		insert testContainer;        
        return testContainer;
    }
    
    //Creates an Pre-Order
    public static Preorder__c createPreOrder(){
        Preorder__c testPreOrder = new Preorder__c();
        testPreOrder.Customer_Name__c = 'preOrderAcc';
        testPreOrder.Container_Number__c = 'preOrderContainer';
        testPreOrder.Customer_Order_Reference__c = 'preOrderRef';
        insert testPreOrder;
        return testPreOrder;
    }
    
    //Creates an Staging Order
    public static Staging_Order__c createStagingOrder(){
        Staging_Order__c testStagingOrder = new Staging_Order__c();
        testStagingOrder.Customer_Order_Reference__c = 'stagingOrderRef';
        testStagingOrder.Customer_Id__c = 'stagingOrderCode';
        insert testStagingOrder;
        return testStagingOrder;
    }
    
    //Creates an Staging Container
    public static Staging_Container__c createStagingContainer(Id stagingOrderId){
        Staging_Container__c testStagingCon = new Staging_Container__c();
        testStagingCon.Staging_Order__c = stagingOrderId;
        testStagingCon.Container_No__c = 'stagingContainer';
        insert testStagingCon;
        return testStagingCon;
    }
    
    //Create ACFS Addresses
    public static List<ACFS_Address__c> createACFSAddresses(Integer noOfAddresses, String StateCode){
        List<ACFS_Address__c> addressRecs = new List<ACFS_Address__c>();
            for(Integer i=0 ; i<noOfAddresses ; i++ ){
                ACFS_Address__c addressRec = new ACFS_Address__c(Name = 'Test Address' + i , State_Code__c = StateCode);
                addressRecs.add(addressRec);
            }
        insert addressRecs;
        return addressRecs;
    }
    
    //Create ACFS Locations
    public static List<ACFS_Location__c> createACFSLocations(List<ACFS_Address__c> listAddresses, Integer noOfLocations, Id cusAccountId){
        List<ACFS_Location__c> listLocations = new List<ACFS_Location__c>();
        for(ACFS_Address__c addressRec : listAddresses){
            for(Integer i=0 ; i<noOfLocations ; i++ ){
                ACFS_Location__c locationRec = new ACFS_Location__c(Name = addressRec.Name + ' Location' + i ,ACFS_Address__c = addressRec.Id,Account__c = cusAccountId, Location_Type__c = ACFS_Constants.LOCATION_TYPE_CUSTOMER);
                listLocations.add(locationRec);
            }
        }
        insert listLocations;
        return listLocations;
    }
    
     public static User createPortalAccountOwner() {  
         UserRole portalRole = new UserRole(DeveloperName = 'CustomRole', Name = 'CustomRoleName', PortalType='None' );  
         insert portalRole;  
         System.debug('portalRole is ' + portalRole);  
         Profile sysAdminProfile = [SELECT Id FROM Profile WHERE name = :ACFS_Constants.SYSADMINPROFILE];  
         User portalAccountOwner = new User(  
             UserRoleId = portalRole.Id,  
             ProfileId = sysAdminProfile.Id,  
             Username = 'portalOwner' + System.currentTimeMillis() + '@test.com',  
             Alias = 'Alias',  
             Email='portal.owner@test.com',  
             EmailEncodingKey='UTF-8',  
             Firstname='Portal',  
             Lastname='Owner',  
             LanguageLocaleKey='en_US',  
             LocaleSidKey='en_US',  
             TimeZoneSidKey = 'Australia/Sydney'  
         );  
         insert portalAccountOwner; 
         return portalAccountOwner;  
   } 
    
  
    public static void createCommunityUser(User portalAccountOwner) {  
     System.runAs ( portalAccountOwner ) {  
       //Create account  
       Account portalAccount = new Account(  
           Name = 'portalAccount',  
           OwnerId = portalAccountOwner.Id  
       );  
       insert portalAccount; 
         
       //Create contact  
       Contact portalContact = new Contact(  
           FirstName = 'portalContactFirst',  
           Lastname = 'portalContactLast',  
           AccountId = portalAccount.Id,  
           Email = 'portalContact' + System.currentTimeMillis() + '@test.com'  
       );  
       insert portalContact; 
         
       Profile customerProfile = [select id from Profile where name=:ACFS_Constants.CUSPROFILE ];

       User communityUser = new User(  
           ProfileId = customerProfile.Id,  
           FirstName = 'CommunityUserFirst',  
           LastName = 'CommunityUserLast',  
           Email = 'community.user@test.com',  
           Username = 'community.user.' + System.currentTimeMillis() + '@test.com',  
           Title = 'Title',  
           Alias = 'Alias',  
           TimeZoneSidKey = 'Australia/Sydney',  
           EmailEncodingKey = 'UTF-8',  
           LanguageLocaleKey = 'en_US',  
           LocaleSidKey = 'en_US',  
           ContactId = portalContact.id  
       );  
       insert communityUser;
     }  
   }  
    
   //Create ACFS Integration Cistomer LookUp
    public static ACFS_Integration_Customer_Lookup__c createIntegrationCustomerLookup(String stateCode , String sender,String customercode,String addresscode){
        
        //Create Address 
        List<ACFS_Address__c> addresses =  createACFSAddresses(1, stateCode);
        
        Id nationalCustomerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('National Customer').getRecordTypeId();
        //Create National Customer Account
        Account acc = new Account(Name = 'BMART Acc'  , CC_Customer_Code__c = 'bmartacc', RecordTypeId = nationalCustomerRecordTypeId, Is_Active__c = true,Is_Consignee__c=true);
       
        insert acc;
        
        //Create ACFS Location
        List<ACFS_Location__c> locations = createACFSLocations(addresses,1,acc.id);
        
            
        ACFS_Integration_Customer_Lookup__c icl = new ACFS_Integration_Customer_Lookup__c();
        icl.Integration_Sender__c = sender;
        icl.Integration_Customer_Code__c = customercode;
        icl.Integration_Address_Code__c = addresscode;
        icl.ACFS_Location__c = locations.get(0).Id;
        icl.SFDC_Account_Record__c = acc.id;
        System.debug('@@ icl' + Database.insert(icl, false));
        return icl;
    }
    
    public static ACFS_Address__c createPort(String acfsCode){
        ACFS_Address__c port = new ACFS_Address__c();
        port.Name = acfsCode;
        port.ACFS_Code__c = acfsCode;
        port.Address_Timezone__c = 'Australia/Perth';
        port.ACFS_Primary_Type__c = 'Port';
        
        Database.insert(port, false);
        return port;
    }
    
    
     
}