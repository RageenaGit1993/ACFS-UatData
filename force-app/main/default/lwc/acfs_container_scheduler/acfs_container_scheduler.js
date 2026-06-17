/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-16-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   11-27-2020   TQDev   Initial Version
**/
import { LightningElement } from 'lwc';
import * as utils from 'c/acfs_utils';

export default class Acfs_container_scheduler extends LightningElement {
    showTable = false;
    showLocation = true;
    filterData = {}
    handleNext(e){
        this.showTable = true;
        this.showLocation = false;
        this.filterData = utils.doClone(e.detail);
    }
    handleBack(e){
        this.showTable = false;
        this.showLocation = true;
        this.filterData = utils.doClone(e.detail);
    }
    handleRefresh(e){
        //this.template.querySelector('c-acfs_container_allocations').updateAllocations();
    }
}