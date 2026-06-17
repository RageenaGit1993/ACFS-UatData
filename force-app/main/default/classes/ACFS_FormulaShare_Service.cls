/**
* @author   : TQDev
* @Used for : used in trigger handler to fire up formula share calculation to enable programmatic sharing
* @TestClass: 
* @History  : 
*/
public class ACFS_FormulaShare_Service {
    
    public static void processFormulaShare(){
        sdfs.FormulaShareHelper helper = new sdfs.FormulaShareHelper();
        insert helper.getSharesToInsert();
        delete helper.getSharesToDelete();

    }
     
}