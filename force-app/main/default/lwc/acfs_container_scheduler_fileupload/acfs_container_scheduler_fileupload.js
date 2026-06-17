/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-01-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   11-30-2020   TQDev   Initial Version
**/
import { LightningElement,api } from 'lwc';
import papaparsejs from '@salesforce/resourceUrl/papaparse';
import * as utils from 'c/acfs_utils';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Acfs_container_scheduler_fileupload extends LightningElement {
    enableUpload = false;
    parseResult = {};

    @api maxFileSize = 5000000;
    get containerCount(){
        return (this.parseResult.data) ? this.parseResult.data.length : 0;
    }
    renderedCallback() {
        if (this.loadScript) {
            return;
        }
        Promise.all([
            loadScript(this,papaparsejs)
        ])
        .then(() => {
            this.init();
        })
        .catch(error => {
            console.error(utils.doClone(error));
        })
        .finally(()=>{
            this.loadScript = true;
        })
    }
    init(){
        this.enableUpload = true;
    }
    handleFileUpload(e){
        let loadedFile = this.template.querySelector('input.file').files[0];
        //CHECK FILE EMPTY
        if (!loadedFile) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'ERROR',
                message: 'FILE EMPTY',
                variant: 'error',
            }));
            return;
        }
        //CHECK BIG FILE
        if (loadedFile.size > this.maxFileSize) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'ERROR',
                message: 'FILE TOO BIG, max file size: '+this.maxFileSize/1000000 + ' MB',
                variant: 'error',
            }));
            return;
        }
        //File has header, autoconvert string to numbers, skip blank lines
        Papa.parse(loadedFile, {
            header: true,
            dynamicTyping: true,
            skipEmptyLines: 'greedy',
            complete :(results,file)=>{
                this.enableUpload = false;
                this.parseResult = results;
            },
            error : (err, file)=> {
                this.enableUpload = true;
                console.error("ERROR:", utils.doClone(err), utils.doClone(file));
                this.dispatchEvent(new ShowToastEvent({
                    title: 'ERROR',
                    message: 'FILE PARSE ERROR'+JSON.stringify(err),
                    variant: 'error',
                }));
            }
        });
    }
    handleImportRecords(e){
        this.enableUpload = true;
        this.dispatchEvent(new CustomEvent("fileparse", {detail:utils.doClone(this.parseResult)}));
    }
}