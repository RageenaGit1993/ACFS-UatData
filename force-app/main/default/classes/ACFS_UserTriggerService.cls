/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @TestClass		  : ACFS_UserTriggerServiceTest
 * @last modified on  : 12-15-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-14-2020   TQDev   Initial Version
**/

public class ACFS_UserTriggerService {
        
    /**
    * @description : Check if community user record is updated. Call future method to update associated contact
    * @author : TQDev | 11-14-2020 
    * @param : Trigger.New Map, Trigger.Old Map
    **/
     public static void processCommunityUserUpdate(Map<Id, SObject> mapNewUserRecords, Map<Id, SObject> mapOldUserRecords){
         try {
             Map<Id, SObject> mapNewUserRecsToProcess = new Map<Id,SObject>();
             Map<Id, SObject> mapOldUserRecsToProcess = new Map<Id,SObject>();
             Map<Id, Boolean> mapFieldCheckResult = new Map<Id,Boolean>();
             Set<Id> fieldValueUpdatedUserIds = new Set<Id>();
             for(Id userRecId : mapNewUserRecords.keySet()){
                User newUserRec = (User)mapNewUserRecords.get(userRecId); 
                User oldUserRec = (User)mapOldUserRecords.get(userRecId);             
                if(String.isNotBlank(newUserRec.ContactId) && newUserRec.IsPortalEnabled){
                    mapNewUserRecsToProcess.put(userRecId, newUserRec);	
                    mapOldUserRecsToProcess.put(userRecId, oldUserRec);
                }
            }
            If(mapNewUserRecsToProcess.size() > 0){
                 mapFieldCheckResult = ACFS_Utilities.isRecordFieldChanged(ACFS_Constants.FIELDAPI_USERCONTACT_LIST,mapNewUserRecsToProcess,mapOldUserRecsToProcess,False);            
                 System.debug('-----> mapFieldCheckResult:' + mapFieldCheckResult);
                 for(Id recId : mapFieldCheckResult.keySet()){
                     If(mapFieldCheckResult.get(recId)){
                         System.debug('-----> Field Value Changed');
                         User userRec = (User)mapNewUserRecords.get(recId);
                         fieldValueUpdatedUserIds.add(recId);
                     }
                 } 
                 System.debug('-----> setUserId:' + fieldValueUpdatedUserIds);
                 if(fieldValueUpdatedUserIds.size()>0){
                     updateCommunityContacts(fieldValueUpdatedUserIds);
                 }
                
        	}
		}catch(Exception ex) {
        	System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_USER_ERROR, ACFS_Constants.METHODNAME_USER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog);            
        }          
    }
    
    /**
    * @description : Method to update community user contact records 
    * @author : TQDev | 11-14-2020 
    * @param : Set of modified community user ids
    **/
    @Future
    public static void updateCommunityContacts(Set<Id> userIDs) {
        
            List<User> listUpdatedUsers = new List<User>([select ContactId,Email,FirstName,LastName,Title, MobilePhone, Phone
                                          from User
                                          where Id=:userIDs]);
            System.debug('----->listUpdatedUsers:' + listUpdatedUsers);
            List<Contact> listToUpdateContact = new List<Contact>();
            If(listUpdatedUsers.size() > 0){
                for(User userRec : listUpdatedUsers){
                    Contact contactRec = new Contact(Id=userRec.ContactId,FirstName=userRec.FirstName,LastName=userRec.LastName,Title=userRec.Title, MobilePhone = userRec.MobilePhone , Phone = userRec.Phone, Email = userRec.Email);
                    listToUpdateContact.add(contactRec);
                }
            }
            System.debug('----->listToUpdateContact:' + listToUpdateContact);
            If(listToUpdateContact.size()>0){
                	List<Database.SaveResult> updateResults = Database.update(listToUpdateContact, false);
                    for (Database.SaveResult sr : updateResults) {
                    	if (!sr.isSuccess()) {
                        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_USER_ERROR, ACFS_Constants.METHODNAME_USER_FUTUREMETHOD_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                            UTIL_Logging.logException(exLog);  
                        }
        		    }                	  
            } 
        
    }
    
}