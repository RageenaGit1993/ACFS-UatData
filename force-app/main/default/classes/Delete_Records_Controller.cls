public class Delete_Records_Controller {
    
    public String warningMsg { get; set; }  
    public Boolean validList { get; set; }
    ApexPages.StandardSetController m_sc = null;
    
    List<Integration_Paperless_Error__c> selectedErrorList = new List<Integration_Paperless_Error__c>();
    
    public Delete_Records_Controller(ApexPages.StandardSetController controller) {
            m_sc = controller;
            controller.setPageSize(10);
            selectedErrorList = (List<Integration_Paperless_Error__c>) controller.getSelected();
            System.debug(selectedErrorList);
        
        	String roleId = System.userInfo.getUserRoleId();
        	System.debug('***** roleId ***** '+ roleId);
            String usrRole = [select id, name, userRole.name from user 
                                  where UserRoleId  =: roleId limit 1].UserRole.Name;
        	System.debug('***** usrRole ***** '+ usrRole);
        	
            /*if('ACFS_CSO' != usrRole){
               validList = false;
               warningMsg = 'You do not have access to delete the records.'; 
            }
            else */if(selectedErrorList.isEmpty()){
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