@isTest()
public class ACFS_ListViewControllerTest{
    
    private static testmethod void ListViewControllerTest(){
        
        Case caseRec = new Case(Subject ='Test',Origin='Web');
        insert caseRec;
        PageReference pageRef = Page.CaseListView;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', caseRec.Id);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(new List<Case>{caseRec});
        sc.setSelected(new List<Case>{caseRec});
        test.startTest();
        ACFS_ListViewController l = new ACFS_ListViewController(sc);
		test.stopTest();
    }

}