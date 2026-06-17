/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 03-01-2021
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   01-03-2021   TQDev   Initial Version
**/
@isTest
public class ACFS_VesselScheduleTriggerHandlerTest {
    public static testmethod void testInsertVessesSchedules(){
        Vessel_Schedule__c vs = new Vessel_Schedule__c();
        vs.Ship_Operator_Voyage_In__c = '0576-019S';
        vs.Lloyds_ID__c = '9444962';
        vs.Ship_Name__c = 'A KIBO';
        vs.ETA_Date__c = Date.today().addDays(5);
        vs.UN_Loc_Code__c = 'PHMNL';
        vs.Name = 'dummy';
        vs.TimeZone__c = 'Australia/Perth';
        insert  vs;
        
        List<Vessel_Schedule__c> vss = [select id,Name,Vessel_Schedule_Name_ACFS__c from Vessel_Schedule__c limit 1];
        
        if(!vss.isEmpty()){
            Vessel_Schedule__c vesselSchedule = vss[0];
            System.assertEquals(vesselSchedule.Vessel_Schedule_Name_ACFS__c, vesselSchedule.Name);
            System.debug('vs'+ vesselSchedule);
        }
        try{

            vs.Import_Storage_Start_Date_Text__c = '2023-08-19T07:35:00';
            update vs;
            
            delete vs;          
        }Catch(Exception exp){
            
        }    

    }
}