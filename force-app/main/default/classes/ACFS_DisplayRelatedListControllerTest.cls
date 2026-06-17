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
public class ACFS_DisplayRelatedListControllerTest {
    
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
        
        ACFS_Location_Master_Data__c masterData = new ACFS_Location_Master_Data__c();
        masterData.Port_Code__c = hack;
        masterData.Terminal_ID__c = 'DPWARE';
        masterData.ACFS_Code__c = 'DPWORLDMB';
        masterData.Type__c = 'Wharf';
        insert masterData;

        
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
    static void getRecordsTest() {
        
        List<Vessel_Schedule__c> vsList = [select id from Vessel_Schedule__c];
        
        if(!vsList.isEmpty()){
            Vessel_Schedule__c vs = vsList.get(0);
            Test.startTest();
            Integer total = ACFS_DisplayRelatedListController.getTotalCount(vs.Id, 'Vessel_Schedule__c','ACFS_Container__c','VBS_Status__c  = \'Not Booked\'');
            System.debug('@Total'+ total);
            ACFS_DisplayRelatedListController.getRecords(vs.Id, 'Vessel_Schedule__c', 
                                                             'ACFS_Container__c', 'VBS_Not_Booked',
                                                             null, null, 'VBS_Status__c  = \'Not Booked\'');
            Test.stopTest();
        }
        
    }

    @isTest 
    static void sendRecordsForPlanningTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        String planningStatus = 'Planning – Slots';
        String wharfRequiredDate = '2022-02-04';
        String planningReference =  'DPW 24/1 Stack Run';
        
        if(!containerList.isEmpty()){
            Test.startTest();
           ACFS_DisplayRelatedListController.sendRecordsForPlanning(containerList,
                                                                    planningStatus, 
                                                                    wharfRequiredDate, 
                                                                    planningReference);
            Test.stopTest();
        }
        
    }

    @isTest 
    static void requestCancellationTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
     
            Test.startTest();
        	ACFS_DisplayRelatedListController.requestCancellation(containerList);
            Test.stopTest();
        }
        
    }    

     @isTest 
    static void saveContainerRecordsTest() {
        
        List<ACFS_Container__c> containerList = [select id,Job_Type__c from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
     
            Test.startTest();
        	ACFS_DisplayRelatedListController.saveContainerRecords(containerList);
            Test.stopTest();
        }
        
    } 
    
     @isTest 
    static void getWhereClauseTest(){
        ACFS_GetContainerList.Requests request = new ACFS_GetContainerList.Requests();
        request.portId = UserInfo.getUserId();
        request.vbsPlanningReference = 'DP';
        request.vbsPlanningStatus = 'Not Booked';
        request.wharfId = UserInfo.getUserId();
        request.wharfRequiredDate = System.today();
        
        List<ACFS_GetContainerList.Requests> requests = new List<ACFS_GetContainerList.Requests>{request};
        ACFS_GetContainerList.getWhereClause(requests);
    }
    
    @isTest 
    static void updatePortReferenceTest(){
        
        List<ACFS_Container__c> containerList = [select id,Name,Vessel_Schedule__r.ACFS_Code__c from ACFS_Container__c];
        String uploadText = '|14/02/2022|3:02|3:02|14/02/2022|4:02|4:02|16060710';
        if(!containerList.isEmpty()){
        	
            ACFS_Container__c container = containerList.get(0);
            container.Name = 'KM' + System.today();
            Database.update(container, false);
            String containerName = container.Name;
            String acfsCode = container.Vessel_Schedule__r.ACFS_Code__c;
             System.debug('@containerName'+containerName);
             System.debug('@acfsCode'+acfsCode);
            uploadText =acfsCode+'|'+containerName + uploadText;
            System.debug('@uploadText'+uploadText);
            ACFS_UpdatePortReference.Request request = new ACFS_UpdatePortReference.Request();
			request.csvString = uploadText;
            List<ACFS_UpdatePortReference.Request> requests = new List<ACFS_UpdatePortReference.Request>{request};
            ACFS_UpdatePortReference.execute(requests);
        }
        
    }

    @isTest 
    static void deliverySchedulingUploadTest(){
        
        List<ACFS_Container__c> containerList = [select id,Name from ACFS_Container__c];
        System.debug('@containerList --> '+containerList.size());
        
        List<ACFS_Container__c> containerToUpdate = new List<ACFS_Container__c>();

        String uploadTextPlaceHolder = '|13:00|5|Please call when arrive';
        if(!containerList.isEmpty()){
        	
            ACFS_Container__c container0 = containerList.get(0);
            container0.Name = 'DS' + System.today();
            container0.Timezone__c = 'Australia/Brisbane';
            containerToUpdate.add(container0);

            ACFS_Container__c container1 = containerList.get(1);
            container1.Name = 'DS1' + System.today();
            container1.Timezone__c = 'Australia/Brisbane';
            containerToUpdate.add(container1);

            ACFS_Container__c container2 = containerList.get(2);
            container2.Name = 'DUP' + System.today();
            container2.Timezone__c = 'Australia/Brisbane';
            containerToUpdate.add(container2);

            /*ACFS_Container__c container3 = containerList.get(3);
            container3.Name = 'DUP' + System.today();
            container3.Timezone__c = 'Australia/Brisbane';
            containerToUpdate.add(container3);*/


            //System.debug('@container0List --> '+containeroList);
            
            Database.update(containerToUpdate, false);

            List<ACFS_Container__c> containeroList = [select id,Name from ACFS_Container__c];
            System.debug('@container0List --> '+containeroList);

            String uploadText = '';
            String container0Name = container0.Name;
            Date dToday = Date.today(); 
            String dateStr = dToday.day() + '/' + dToday.month() + '/' + dToday.year(); 
            uploadText =container0Name+'|'+ dateStr + uploadTextPlaceHolder + '\n' ;
            System.debug('@uploadText 1 @ '+uploadText);

            String container1Name = container1.Name;
            String dateStrP = dToday.day() -2 + '/' + dToday.month() + '/' + dToday.year(); 
            uploadText += container1Name+'|'+ dateStrP + uploadTextPlaceHolder + '\n' ;
            System.debug('@uploadText 2 @ '+uploadText);

            String container2Name = container2.Name;
            uploadText += container2Name+'|'+ dateStr + uploadTextPlaceHolder + '\n' ;
            System.debug('@uploadText 3 @ '+uploadText);

            /*String container3Name = container3.Name;
            uploadText += container3Name+'|'+ dateStr + uploadTextPlaceHolder + '\n' ;
            System.debug('@uploadText 4 @ '+uploadText);*/

            System.debug('@uploadText'+uploadText);
            ACFS_DeliverySchedulingUpload.Request request = new ACFS_DeliverySchedulingUpload.Request();
			request.csvString = uploadText;
            List<ACFS_DeliverySchedulingUpload.Request> requests = new List<ACFS_DeliverySchedulingUpload.Request>{request};
            ACFS_DeliverySchedulingUpload.execute(requests);
        }
        
    }
}