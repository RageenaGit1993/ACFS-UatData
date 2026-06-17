public class Delete_IPE_Records_Controller {
    
    public String warningMsg { get; set; }  
    public Boolean validList { get; set; }
    String usrGroup = System.Label.Delete_Access_Group;
    ApexPages.StandardSetController m_sc = null;
    
    List<Integration_Paperless_Error__c> selectedErrorList = new List<Integration_Paperless_Error__c>();
    
    public Delete_IPE_Records_Controller(ApexPages.StandardSetController controller) {
            m_sc = controller;
            controller.setPageSize(10);
            selectedErrorList = (List<Integration_Paperless_Error__c>) controller.getSelected();
            System.debug(selectedErrorList);
        
        	Set<Id> memberIDs = new Set<Id>();
            for(GroupMember gm : [select UserOrGroupId from GroupMember where GroupId in (select id from Group where name =: usrGroup)]){
                memberIDs.add(gm.UserOrGroupId);
            }

            Set<Id> usrIDs = new Set<Id>();
            for(User usr : [select Id from user where id in: memberIDs]){
                usrIDs.add(usr.Id);
            }
        	
            if(!usrIDs.contains(UserInfo.getUserId())){
               validList = false;
               warningMsg = 'You do not have access to delete the records.'; 
            }
            else if(selectedErrorList.isEmpty()){
                validList = false;
                warningMsg = 'Please select at least one record to be able to delete.';
            }else{
                warningMsg = selectedErrorList.size() + ' records will be deleted.';
                validList = true;
            }
            
            System.debug(warningMsg);
            if(!String.isEmpty(warningMsg)){
                ApexPages.Message message = new ApexPages.Message(ApexPages.Severity.WARNING, warningMsg);
                ApexPages.addMessage(message);
            }
            
        }
    
    public PageReference delete_now() {
         try{
              Database.delete(selectedErrorList, false);
            }catch(System.DmlException e){
              for (Integer i = 0; i < e.getNumDml(); i++) {
                   // Process exception here
                   warningMsg = warningMsg +' '+e.getDmlMessage(i);
                   System.debug(e.getDmlMessage(i)); 
             }      
            }
        if(!String.isEmpty(warningMsg)){
                ApexPages.Message message = new ApexPages.Message(ApexPages.Severity.WARNING, warningMsg);
                ApexPages.addMessage(message);
        }

    return m_sc.cancel();
    }
}