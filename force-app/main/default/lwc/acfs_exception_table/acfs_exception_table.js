/**
 * @description       : Exception table for each priority
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-11-2020
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-04-2020   TQDev   Initial Version
**/
import { LightningElement,track, api } from 'lwc';

//Constants
const MAP_PRIORITY_ICON = {
    'HIGH' : 'action:close',
    'MEDIUM' : 'action:priority',
    'LOW'   : 'action:info',
};

export default class Acfs_exception_table extends LightningElement {
    @api priorityKey;
    @api tableData;

    get priorityIcon(){
        return MAP_PRIORITY_ICON[this.priorityKey];
    }

}