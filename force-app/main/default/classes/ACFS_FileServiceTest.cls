/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-10-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-09-2021   TQDev   Initial Version
**/
@isTest
public with sharing class ACFS_FileServiceTest {

    public static testmethod void saveFilesTest(){
        List<ACFS_FileServices.FileRecord> fileRecords = new List<ACFS_FileServices.FileRecord>();
        for(Integer i=0; i< 5;i++){
            ACFS_FileServices.FileRecord fileRecord = new ACFS_FileServices.FileRecord(); 
            fileRecord.base64Data = 'Test'+i.format();
            fileRecord.fileName ='Test'+i.format();
            fileRecord.documentType = 'Test'+i.format();
            fileRecords.add(fileRecord);
        }

        Test.startTest();
        
        String savedFilesStr = ACFS_FileServices.saveFiles(JSON.serializePretty(fileRecords), UserInfo.getUserId(), true);
        
        Test.stopTest();

        List<ACFS_FileServices.FileRecord> savedFileRecords = (List<ACFS_FileServices.FileRecord>) JSON.deserializeStrict(savedFilesStr, List<ACFS_FileServices.FileRecord>.class);
        for(Integer i=0; i< 5;i++){
            system.assertEquals(true, !String.isBlank(savedFileRecords[i].Id));
        }

        boolean saveFail = false;
        try {
            ACFS_FileServices.saveFiles('test', UserInfo.getUserId(), true);
        } catch (Exception e) {
            saveFail = true;
        }
        system.assertEquals(true, saveFail);
    }
}