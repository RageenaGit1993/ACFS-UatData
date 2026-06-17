@isTest
public class EDOPIN_SchedulerTest {
 public static testMethod void testschedule() {
		Test.StartTest();
		EDOPIN_Scheduler testsche = new EDOPIN_Scheduler();
		String sch = '0 0 0/4 1/1 * ? *';
		system.schedule('Test status Check', sch, testsche );
		Test.stopTest();
	}
}