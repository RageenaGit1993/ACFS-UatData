/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-11-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-09-2021   TQDev   Initial Version
**/
@isTest
public with sharing class ACFS_TimeZoneConversionServiceTest {
    
    public static testmethod void populateTimeStampsTest() {
        
        Test.startTest();
            map<String,TZField__mdt> tzFieldMap = ACFS_MetadataService.getTZFieldConfigs('ACFS_Container__c');
			system.assertEquals(true,!tzFieldMap.isEmpty());
    
	        ACFS_Container__c container = new ACFS_Container__c();
            container.Collection_Request_Received_text__c = '2021-01-13T15:00:00.000+1000';
            container.Integration_Timezone__c  = 'Australia/Brisbane';
            container.Timezone__c  = 'Australia/Brisbane';
        	container = (ACFS_Container__c) ACFS_TimeZoneConversionService.populateTimeStamps(container, null);
        Test.stopTest();
        
        System.assertEquals(DateTime.newInstanceGmt(2021, 1, 13, 5, 0, 0),container.get(tzFieldMap.get('Collection_Request_Received_text__c').DateTime_Field__r.QualifiedApiName));
    }
    
    public static testmethod void populateTimeStampsExceptionTest() {
        
        Test.startTest();
        	map<String,TZField__mdt> tzFieldMap = ACFS_MetadataService.getTZFieldConfigs('ACFS_Container__c');
			system.assertEquals(true,!tzFieldMap.isEmpty());
        
	        ACFS_Container__c container = new ACFS_Container__c();
            container.Collection_Request_Received_text__c = '2021-01-13';
            container.Timezone__c = 'Australia/Brisbane';
            container = (ACFS_Container__c) ACFS_TimeZoneConversionService.populateTimeStamps(container, null);
        Test.stopTest();
        
        System.assertEquals(null,container.get(tzFieldMap.get('Collection_Request_Received_text__c').DateTime_Field__r.QualifiedApiName));
    }
}