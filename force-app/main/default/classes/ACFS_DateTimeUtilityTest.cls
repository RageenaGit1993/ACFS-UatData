@isTest
public class ACFS_DateTimeUtilityTest {

    @isTest static void dateTimeGMTFormatTest() {
        //2021-09-21T00:00:00.000+0000
        //2021-11-25T05:49:38.230+0000
         ACFS_DateTimeUtility.Request req = new ACFS_DateTimeUtility.Request();
            req.methodName = 'Datetime.formatGMT';
        
        List<ACFS_DateTimeUtility.Result> results = 
                    ACFS_DateTimeUtility.methods(new List<ACFS_DateTimeUtility.Request>{req});
        System.debug(''+JSON.serialize(results));
    }
}