/**
 * @description       : Exception screen component in container record
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-11-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-04-2020   TQDev   Initial Version
**/
//LWC
import { LightningElement,api,track, wire } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';

//Apexclasses
import getContainerRecord from '@salesforce/apex/ACFS_ContainerExceptionController.getContainerRecord';
import getExceptionMetadata from '@salesforce/apex/ACFS_ContainerExceptionController.getExceptionMetadata';

//Static Resources
import momentjs from '@salesforce/resourceUrl/momentjs';
import * as utils from 'c/acfs_utils';

//Constants
const PRIORITY = ['HIGH', 'MEDIUM', 'LOW'];

export default class Acfs_exception_screen extends LightningElement {
    @api recordId;
    container;
    allExceptionMetadata = [];
    systemCurrentTime = '';
    filteredExceptions = [];
    exceptionsByPriority = [];
    @track exceptionsByPriorityByGroup = [];
    isLoading= false;

    connectedCallback(){
        this.isLoading = true;
        Promise.all([
            getContainerRecord({ containerId: this.recordId}),
            loadScript(this,momentjs),
        ]).then((results) => {
            this.container = utils.doClone(results[0]);
            return getExceptionMetadata();
        }).then((metadataResults)=>{
            this.constructMetadata(metadataResults);
        })
        .catch(error => {
            console.error(utils.doClone(error)); 
            console.error(JSON.stringify(error));
            console.log('Error:' + error.message);
        }).finally(()=>{
            this.isLoading = false;
        });
    }

    //Construct metadata
    constructMetadata(queriedMetadataResults){
        this.allExceptionMetadata = queriedMetadataResults.reduce((result, item) => {
            result.push({ 
                id          : item.Id, 
                priority    : item.Priority__c.toUpperCase(),
                grouping    : item.Grouping__c,
                expFieldAPI : item.Exception_Message_Field_API__c,
                dueDateAPI  : item.Due_Date_Field_API__c,
                expMessage  : item.Exception_Message__c,
                minOffset   : item.Minimum_Offset__c,
                maxOffset   : item.Maximum_Offset__c,
                timeline    : item.Timeline__c,
                action      : item.Action__c,
            });
            return result;
        }, []); 
        this.filterAndGroupExceptions(); 
    }

    //Filter exceptions in range and group by priority, grouping
    filterAndGroupExceptions(){
        let uniqueNum = 1;
        this.filteredExceptions = this.allExceptionMetadata.reduce((result, eachMetadata) => {
            let dueDateVal = this.container[eachMetadata.dueDateAPI];
            let expMsgVal  = this.container[eachMetadata.expFieldAPI];
            //If exception is in range defined in metadata add to filtered exveptions.
            if(dueDateVal && expMsgVal){
                let expValid = this.isExceptionInRange(dueDateVal, eachMetadata.minOffset, eachMetadata.maxOffset, eachMetadata.priority);
                if(expValid){
                    result.push({
                        priority    : eachMetadata.priority, 
                        grouping    : eachMetadata.grouping, 
                        expname     : eachMetadata.expMessage,
                        expmessage  : this.container[eachMetadata.expFieldAPI],
                        timeaway    : eachMetadata.timeline,
                        action      : eachMetadata.action,
                        index       : uniqueNum,
                    });
                    uniqueNum++;
                }
            }
            return result;
        }, []);
        //Group exceptions by priority [HIGH, MEDIUM, LOW ] for each table       
        this.exceptionsByPriority = utils.groupBy(this.filteredExceptions,'priority');
        //For each priority group exceptions by grouping [EDO Error, Missing Info] 
        Object.keys(this.exceptionsByPriority).forEach(key => {
            let exceptionsByGroup = utils.groupBy(this.exceptionsByPriority[key],'grouping');
            let ecceptionsByGroupByValues = [];
            Object.keys(exceptionsByGroup).forEach(groupKey => {
                ecceptionsByGroupByValues.push({value: exceptionsByGroup[groupKey],key : groupKey });
            });
            this.exceptionsByPriorityByGroup.push({value: ecceptionsByGroupByValues,key : key });
        });
        this.exceptionsByPriorityByGroup.sort(function(a,b){
            return PRIORITY.indexOf(a.key) - PRIORITY.indexOf(b.key);
        });
    }
    
   //To check if exception is in range
   isExceptionInRange(dueDate , minOff , maxOff ,expPriority){
        var todayDate = new Date();
        let todayDateInUTC = todayDate.toUTCString();
        let todayDateUTC = moment(todayDateInUTC);
        let expDueDate = moment(dueDate);
        let offsetDiff = expDueDate.diff(todayDateUTC, 'days');
        if(expPriority === PRIORITY[0]){
            return (offsetDiff <= maxOff);
        }else{
            return (offsetDiff <= maxOff && offsetDiff > minOff)
        }
   }
       
}