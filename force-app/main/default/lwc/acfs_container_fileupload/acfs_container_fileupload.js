/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-08-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-04-2021   TQDev   Initial Version
**/
import { LightningElement, api } from 'lwc';
import { FlowAttributeChangeEvent, FlowNavigationNextEvent,FlowNavigationFinishEvent } from 'lightning/flowSupport';
import * as utils from 'c/acfs_utils';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveFiles from '@salesforce/apex/ACFS_FileServices.saveFiles';

export default class Acfs_container_fileupload extends LightningElement {
    @api recordId;
    @api documentType = '';
    @api navigateToNext = false;
    @api fileSaved = false;
    @api saveImmediately = false;
    @api isRequired = false;
    @api availableActions = [];
    @api errorMessageWhenRequired = 'Required Files'
    fileList = [];

    handleFileChange(e){
        
        let ele = this.template.querySelector('lightning-button');
        if(ele){
            ele.disabled = !e.detail;
        } 
    
    }
    handleSave(e){
        let ele = this.template.querySelector('c-acfs_fileupload');
        if(ele){
            this.fileList = ele.getUploadedFiles();
        } 

        if(!this.fileList.length){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'No Files uploaded',
                    message: 'Unable to load files ',
                    variant: 'error',
                }),
            );
        }
        //Convert to apex format
        let strFilesList = [];
        this.fileList.forEach(f=>{
            strFilesList.push({
                base64Data : f.base64Data,
                documentType : this.documentType,
                fileName : f.fileName
            })

        })
        // save to server
        saveFiles({ strFilesList : JSON.stringify(strFilesList),
                    parentId : this.recordId, 
                    doCommit:this.saveImmediately})
        .then(result =>{
            this.sendSuccessEvent();
        })
        .catch(error =>{
            console.error(error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error while uploading File',
                    message: 'Check logs ',
                    variant: 'error',
                }),
            );
        })
    }

    sendSuccessEvent(){
        //Set flow variable
        this.dispatchEvent(new FlowAttributeChangeEvent('fileSaved', true));
        //Go to next screen
        this.handleGoNext();
    }
    
    // navigate to the next screen
    handleGoNext() {
        if(!this.navigateToNext) return;
        if (this.availableActions.find(action => action === 'NEXT')) {
            this.dispatchEvent(new FlowNavigationNextEvent());
        }
        if (this.availableActions.find(action => action === 'FINISH')) {
            this.dispatchEvent(new FlowNavigationFinishEvent());
        }
    }

    //Called from Flow action/ button
    @api
    validate() {
        if(!this.isRequired){
            return { isValid: true }; 
        }
        if(this.fileList.length) { 
            return { isValid: true }; 
        } 
        else { 
            return { 
                isValid: false, 
                errorMessage: this.errorMessageWhenRequired 
            }; 
        }
    }

}