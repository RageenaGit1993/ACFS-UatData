/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-18-2020
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   11-30-2020   TQDev   Initial Version
**/

public without sharing class ACFS_ContainerScheduler {

    public static String LOCATION_TYPE_CUSTOMER = ACFS_Constants.LOCATION_TYPE_CUSTOMER;

    /**
    * @description : Locations are fetched from the containers visible to the user, filtered by state
    * @author : TQDev | 11-30-2020 
    * @param : stateCode  (NSW,QLD,VIC,WA,SA,NT) 
    **/
    @AuraEnabled(cacheable=true)
    public static string getLocations(String stateCode){
        try {
            if(String.isBlank(stateCode)){
                return null;
            }
            User currentUser = ACFS_UserService.getCurrentUser();
            if(ACFS_Constants.SYSADMINPROFILE.equalsIgnoreCase(currentUser.Profile.Name)){
                List<ACFS_Location__c> locations = [SELECT Id,Name FROM ACFS_Location__c 
                    WHERE ACFS_Address__r.State_Code__c =: stateCode 
                    AND ACFS_Address__r.State_Code__c != null 
                    AND Location_Type__c=: LOCATION_TYPE_CUSTOMER 
                    LIMIT 10000];
                return JSON.serializePretty(locations);
            }

            //Current user Account (Community)
            Id currentUserAccountId = currentUser.AccountId;
            if(String.isBlank(currentUserAccountId)){
                return null;
            }
            list<Id> relatedAccountIds = new List<Id>();

            if( ACFS_Constants.CUSPROFILE.equalsIgnoreCase(currentUser.Profile.Name)){
                relatedAccountIds.add(currentUserAccountId);
            }
            else {
                for(AccountRelationship relatedAccount : [SELECT Id, AccountToId, Type 
                                                            FROM AccountRelationship 
                                                            WHERE AccountFromId=: currentUserAccountId]){
                    relatedAccountIds.add(relatedAccount.AccountToId);                                    
                }
            }
            if(relatedAccountIds.isEmpty()){
                return null;
            }
            
            List<ACFS_Location__c> locations = [SELECT Id,Name FROM ACFS_Location__c 
                WHERE ACFS_Address__r.State_Code__c =: stateCode 
                AND ACFS_Address__r.State_Code__c != null 
                AND Location_Type__c=: LOCATION_TYPE_CUSTOMER 
                AND Account__c in: relatedAccountIds
                LIMIT 10000];
            return JSON.serializePretty(locations);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description : 
    * @author : TQDev | 11-30-2020 
    * @param : deliveryLocationId  
    **/
    @AuraEnabled(cacheable=true)
    public static string getDeliveryAllocations(String deliveryLocationId){
        try {
            if(String.isBlank(deliveryLocationId)){
                return null;
            }
            List<AggregateResult> containersByLocation = [SELECT Required_Time__c,count(Id) allocationCount
                FROM ACFS_Container__c 
                WHERE Delivery_Location__c =: deliveryLocationId
                // AND Closed__c = true
                // AND Scheduling_Status__c = 'Accepted'
                GROUP BY Required_Time__c];

            string query ='';
            query += ' SELECT '+ACFS_Utilities.getAllFields('ACFS_Location__c');
            query += ' FROM ACFS_Location__c ';
            query += ' WHERE Id=:deliveryLocationId ';
            query += ' LIMIT 1';
            system.debug('Query'+query);

            return JSON.serializePretty(new Map<String,String>{
                'location'=> JSON.serializePretty(database.query(query)),
                'allocations'=>JSON.serializePretty(containersByLocation)
            });
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description : 
    * @author : TQDev | 11-30-2020 
    * @param : deliveryLocationId  
    **/
    @AuraEnabled(cacheable=true)
    public static String getContainers(String deliveryLocationId,list<string> containerNumbers){
        try {
            if(String.isBlank(deliveryLocationId)){
                return null;
            }
            
            string query ='';
            query += ' SELECT '+ACFS_Utilities.getAllFields('ACFS_Container__c');
            query += ' FROM ACFS_Container__c ';
            query += ' WHERE Delivery_Location__c=:deliveryLocationId ';
            query += ' AND Scheduling_Status__c != \'Confirmed\' ';
            query += ' AND Closed__c = false '; 
            //Required_Date__c > TODAY
            if(containerNumbers != null && !containerNumbers.isEmpty()){
                query += ' AND Name IN:containerNumbers ';
            }
            query += ' LIMIT 10000';
            system.debug('Query'+query);
            return JSON.serializePretty(database.query(query));
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**
    * @description : update container records
    * @author : TQDev | 11-30-2020 
    * @param : list of containers  
    **/
    @AuraEnabled
    public static String updateContainers(String containerData){
        try {
            if(String.isBlank(containerData)){
                return null;
            }
            list<ACFS_Container__c> containers = (list<ACFS_Container__c>) JSON.deserializeStrict(containerData, list<ACFS_Container__c>.class);
            update containers;
            return JSON.serializePretty(containers);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**
    * @description : Get Columns to Display
    * @author : TQDev | 11-30-2020 
    * @param : objectAPIName  
    **/
    @AuraEnabled(cacheable=true)
    public static String getColumns(string objectApiName){
        try {
            if(String.isBlank(objectApiName)) {
                return null;
            }
            list<ACFS_Tabulator_Columns__mdt> columnsList = ACFS_MetadataService.getTabulatorColumns(objectApiName);
            map<String,Object> picklistMap = new map<String,Object>();
            for(ACFS_Tabulator_Columns__mdt col: columnsList){
                if(col.DataType__c== 'picklist'){
                    picklistMap.put(col.FieldAPI__c,ACFS_Utilities.getPicklistValues(col.ObjectAPI__c,col.FieldAPI__c));
                }
            }
            return JSON.serializePretty(new Map<String,Object>{
                'columnsList' => JSON.serializePretty(columnsList),
                'picklistMap' => JSON.serializePretty(picklistMap)
            });
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}