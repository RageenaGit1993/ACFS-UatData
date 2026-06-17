/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-13-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-13-2020   TQDev   Initial Version
**/

public with sharing class ACFS_UserService {
    
    private static user currentUser ;

    public static User getCurrentUser(){
        if(currentUser == null){
            currentUser = [ SELECT Id,Name, UserName, AccountId, ContactId,Email,ProfileId,Profile.Name
                            FROM USER 
                            WHERE Id=:UserInfo.getUserId() 
                            LIMIT 1];
        }
        return currentUser;
    }
    
    
    
}