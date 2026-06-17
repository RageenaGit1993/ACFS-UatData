@IsTest
public class ACFS_MilestoneServiceTest {
    
    @testsetup
    public static void createtestData(){
        Milestone__c mileStone = new Milestone__c();
        milestone.TimeZone__c = 'Australia/Adelaide';
        mileStone.Event_Date_Time_SF_Text__c = '2021-11-03T00:00:00.000+0000';
        mileStone.Required_Date_Time_SF_Text__c = '2021-11-03T00:00:00.000+0000';
        mileStone.Event_Date_SF__c = Date.newInstance(2025, 05, 19);
        mileStone.Is_DLV_Milestone__c= True;
        mileStone.Required_Time_SF_Txt__c = '11.00';
        mileStone.Event_Time_SF__c = Time.newInstance(12, 08, 0, 0);
        mileStone.Event_Date_Time__c = Datetime.newInstance(2025, 5, 21, 10, 30, 0);
        mileStone.Required_DateTime__c = Datetime.newInstance(2025, 5, 21, 10, 30, 0);
        mileStone.Customer_Code__c = 'HARDERS';
        mileStone.Event_Code__c = 'DLV';
        mileStone.IsEstimate__c = true;
        mileStone.Event_Date_Time_SF__c =  Datetime.newInstance(2025, 5, 21, 10, 30, 0);   
        insert  mileStone;
    }

    @isTest static void updateRequiredDateGMTValuesTest(){
        list<Milestone__c> milestones = [Select id,TimeZone__c,Event_Date_Time_SF_Text__c,Required_Date_Time_SF_Text__c,Event_Date_SF__c,Is_DLV_Milestone__c,Required_Time_SF_Txt__c,Event_Time_SF__c,Event_Date_Time__c,Required_DateTime__c,Customer_Code__c,Event_Date_Time_SF__c from Milestone__c ];
        ACFS_MilestoneService.updateRequiredDateGMTValues(milestones); 
        
    }

}