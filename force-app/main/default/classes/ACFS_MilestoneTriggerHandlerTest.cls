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
public class ACFS_MilestoneTriggerHandlerTest {
    public static testmethod void testInsertVessesSchedules(){
        Milestone__c mileStone = new Milestone__c();
        milestone.TimeZone__c = 'Australia/Adelaide';
        mileStone.Event_Date_Time_SF_Text__c = '2021-11-03T00:00:00.000+0000';
        mileStone.Required_Date_Time_SF_Text__c = '2021-11-03T00:00:00.000+0000';
        insert  mileStone;
        List<Milestone__c> milestones = [select id,Event_Date_Time_Local__c,Event_Date_Time_UTC__c,Time_Zone_Offset__c,
                                                Required_Date_Time_Local__c,Required_Date_Time_UTC__c
                                         from Milestone__c limit 1];
	
        if(!milestones.isEmpty()){
            mileStone = milestones.get(0);
            System.debug('mileStone\t'+mileStone);
            System.assert(mileStone.Time_Zone_Offset__c!=null);
           
        }
        
         mileStone.Event_Date_Time_SF_Text__c = '2021-11-03T22:14:00.000+0000';
         mileStone.Required_Date_Time_SF_Text__c = '2021-11-03T22:14:00.000+0000';
         update mileStone;
        
        delete mileStone;

    }
}