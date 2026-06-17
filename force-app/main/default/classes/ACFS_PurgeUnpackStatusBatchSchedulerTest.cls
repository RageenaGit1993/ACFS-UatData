@IsTest
public class ACFS_PurgeUnpackStatusBatchSchedulerTest {
    
    @testsetup
    public static void createtestData(){
        
        //Initialize the custom setting records
        initializeCustomSettings();

        List<Unpack_Status__c> unpackList = new List<Unpack_Status__c>();
        Datetime cDT = System.now();

        for(Integer i=0; i<14;i++){

            Unpack_Status__c  unpack = new Unpack_Status__c ();
            unpack.Order_Reference_Number__c = 'MOON0555283'+ i;
            unpack.TSI_Number__c = 'TSI_0001'+ i;
            unpack.TSI_Ref_1__c = 'REF-1'+ i;
            unpack.TSI_Ref_2__c = 'REF-2'+ i;
            unpack.Unpacked__c = True ;
            unpack.Unpack_Actual_DateTime_Text__c = string.valueOfGmt(cDT.addHours(3)-i);
            unpack.Unpack_Estimate_DateTime_Text__c = string.valueOfGmt(cDT-i);
            
            unpackList.add(unpack);

        }
        
        System.debug(Database.insert(unpackList, false));

        /*Create Exception Logs*/
        //Initialize list of exception logs
        List<UTIL_Logging.ExceptionLog> logs = new List<UTIL_Logging.ExceptionLog>();

        //Create 10 Exception log records
        for (Integer i=1; i<=10; i++) {

            //Initialize a custom mapping exception
            Exception e = UTIL_Logging.createMappingException(
                'Test Mapping Error: ' + +' ' + String.ValueOf(i)
            );

            //Create a exception log record
            UTIL_Logging.ExceptionLog log = new UTIL_Logging.ExceptionLog(
                e,
                'PurgeLogSchedulerTest',
                'testScheduledPurgeLogs',
                '',
                'Error'
            );

            //add exception log to list
            logs.add(log);
        }

        //Insert exception logs
        UTIL_Logging.logExceptions(logs);
        System.debug(' Data inserted...');
        
    }
    @isTest 
    static void SchedulerTest() {

        Test.startTest();
        ACFS_PurgeUnpackStatusBatchJobScheduler.run(true);  
        Test.stopTest();
    }

     private static void initializeCustomSettings()
  {
    //Create exception logging Custom Setting Record
    Exception_Logging__c exceptionParams = new Exception_Logging__c(
                                                            Exception_Description_Max__c = 255,
                                                            Exception_Details_Max__c = 255,
                                                            Exception_Logs_Purge_Days__c = 30,
                                                            Logging_Enabled__c = true,
                                                            Info__c = true,
                                                            Warning__c = true,
                                                            Debug__c = true,
                                                            Error__c = true
                                                        );
    //insert Exception_Logging__c
    insert exceptionParams;

    //Create integration log custom setting record
    Integration_Logging__c integrationParams = new Integration_Logging__c(
                                                    Integration_Logs_Purge_Days__c = 30,
                                                    Logging_Enabled__c = true,
                                                    Pay_Load_Max__c = 100000
                                                      );

    //insert Integration_Logging__c
    insert integrationParams;
  }
}