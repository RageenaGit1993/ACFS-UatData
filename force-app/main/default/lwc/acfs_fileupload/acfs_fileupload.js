/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-04-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-04-2021   TQDev   Initial Version
**/
import { LightningElement,api,track} from 'lwc';
import * as utils from 'c/acfs_utils';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const MAX_FILE_SIZE = 1500000;

export default class Acfs_fileupload extends LightningElement {
    @api files;
    @track filesUploaded = [];
    filecolumns = [
        { label: 'Name', fieldName: 'name' },
        {
            type: 'button-icon',
            typeAttributes: { alternativeText: 'delete', iconName: 'utility:delete', name: 'delete', title: 'delete', variant: 'bare', iconClass: 'slds-text-color_error' },
        }
    ];
    // connectedCallback() {
    //     if (this.isInitDone) return;

    //     if(this.files){
    //         this.filesUploaded = utils.doClone(this.files);
    //         this.filesUploaded.forEach((f,i)=>{
    //             f['_findex'] = i;
    //             f.name = f.fileName; 
    //             f.ext = f.name.substr(f.name.lastIndexOf('\\') + 1).split('.')[1];  
    //         });
    //     }else{
    //         this.filesUploaded  = [];
    //     }
    //     this.isInitDone = true;
        
    // }
    @api 
    getUploadedFiles(){
        return this.filesUploaded;
    }
    get acceptedFormats() {
        return ['.pdf', '.png', '.doc', '.docx', '.jpeg', '.zip', '.jpg', '.xls', '.xlsx', '.ppt', '.pptx'];
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        switch (actionName) {
            case 'delete':
                this.deleteRow(row);
                break;
            default:
        }
    }
    deleteRow(row) {
        const { id } = row;
        const index = this.findRowIndexById(id);
        if (index !== -1) {
            this.filesUploaded = this.filesUploaded
                .slice(0, index)
                .concat(this.filesUploaded.slice(index + 1));
        }
        this.dispatchEvent(new CustomEvent('filechange',{ detail:this.filesUploaded.length}));
    }

    findRowIndexById(id) {
        let ret = -1;
        this.filesUploaded.some((row, index) => {
            if (row.id === id) {
                ret = index;
                return true;
            }
            return false;
        });
        return ret;
    }

    handleFilesChange(event) {

        if (!event.target.files.length ) return;
         
        let files = Object.values(event.target.files);

        let isLargeFile = files.filter(f => { return f.size > MAX_FILE_SIZE; }).length > 0;

        if (isLargeFile) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error while uploading File',
                    message: 'File size limit exceeded ',
                    variant: 'error',
                }),
            );
            return;
        } 
        

        let idx = this.filesUploaded.length;
        files.forEach(f => {
            idx++;
            f['_findex'] = idx;
            f.fileName = f.name;
            let fr = new FileReader();
            fr.onloadend = (() => {
                let fc = fr.result;
                let base64 = 'base64,';
                let c = fc.indexOf(base64) + base64.length;
                fc = fc.substring(c);
                f.base64Data = encodeURIComponent(fc);
                this.filesUploaded = [...this.filesUploaded,f];
                this.dispatchEvent(new CustomEvent('filechange',{ detail: this.filesUploaded.length }));
                
            });
            fr.readAsDataURL(f);               
        });
    }
}