@isTest
public class ACFS_UUIDUtilityTest {

    @isTest static void uuidTest() {
        //2021-09-21T00:00:00.000+0000
        //2021-11-25T05:49:38.230+0000
        ACFS_UUIDUtility.Request req = new ACFS_UUIDUtility.Request();
            req.containerName = 'TESTABC';
        
        List<ACFS_UUIDUtility.Result> results = 
        ACFS_UUIDUtility.getUUID(new List<ACFS_UUIDUtility.Request>{req});
        System.debug(''+JSON.serialize(results));
    }
}