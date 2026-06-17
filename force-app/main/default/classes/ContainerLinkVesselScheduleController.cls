public class ContainerLinkVesselScheduleController {
     public List<ACFS_Container__c> selContainerLst;
      public String containerIds;

      // Constructor
      public ContainerLinkVesselScheduleController(ApexPages.StandardSetController cntlr){
           selContainerLst = cntlr.getSelected(); //get selected records from account list view
           containerIds = '';  
           for(ACFS_Container__c container : selContainerLst){
               containerIds += container.Id + ','; //build list of ids string concatenated with comma                         
            }
           containerIds = containerIds.removeEnd(','); 
          System.debug('@Container ids'+containerIds);
      } 

      public PageReference redirectToLC(){
            String returnUrl = '/lightning/cmp/c__ACFS_BatchApexProgressIndicator?c__listofContainers='+containerIds;
            PageReference pgReturnPage = new PageReference(returnUrl);
            pgReturnPage.setRedirect(true);
            return pgReturnPage;
      }


}