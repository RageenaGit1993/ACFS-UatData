@isTest
public class ExtractFileFromErrorTest {
    
    public TestMethod static void insertErrors(){
        
        List<Error__c> recList = new List<Error__c>();
        
        Error__c err1 = new Error__c();
        err1.Error_Details__c = 'org.mule.runtime.api.exception.MuleRuntimeException - Could not obtain connection to fetch file /Container_Activity_Update/Event/Process/ACT18251435200818201854.xml, while reading `payload` as Xml. Trace: at main (Unknown), while writing Json. Trace: at main (Unknown)" evaluating expression: "%dw 2.0 output application/json --- payload';
		recList.add(err1);
		        
        Error__c err2 = new Error__c();
        err2.Error_Details__c = '"Could not delete file /COLES/COLESPROD/in/order/ASN_20200823080957860.xml"';
        recList.add(err2);
        
        Error__c noError = new Error__c();
        noError.Error_Details__c = '';
        recList.add(noError);
        
        Test.startTest();
        Database.SaveResult e1 = Database.insert(err1,false);
        System.assertEquals(True, e1.isSuccess());
        Database.SaveResult e2 = Database.insert(err2,false);
        System.assertEquals(True, e2.isSuccess());
        Database.SaveResult e3 = Database.insert(noError,false);
        System.assertEquals(True, e3.isSuccess());
        Test.stopTest();
    }

}