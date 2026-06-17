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
public class ACFS_CustomListViewControllerTest {
    public static testmethod void testController(){
        
        try{
            ACFS_CustomListViewController.listValues('ACFS_Container__c', 'DeveloperName = \'ALL_CONTAINERS\'');
        }Catch(Exception exp){
            
        }    
        
    }
}