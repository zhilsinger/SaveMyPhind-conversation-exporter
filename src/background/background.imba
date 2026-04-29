import browser from 'webextension-polyfill'
import {launchScraping} from "./scraping"
import {initBrowserInterface} from "./initBrowserInterface"

const actionAPI = browser.action || browser.browserAction;

console.log "Background script loaded"

browser.runtime.onInstalled.addListener do(details)
	try
		const currentSettings = await browser.storage.sync.get([
			'filenameTemplate'
			'webhookUrl'
			'outputOptions'
		])
		
		const defaultSettings = {
			filenameTemplate: currentSettings.filenameTemplate || '%Y-%M-%D_%h-%m-%s_%W_%T'
			webhookUrl: currentSettings.webhookUrl || ''
			outputOptions: currentSettings.outputOptions || {
				localDownload: true
				webhook: false
			}
		}
		
		await browser.storage.sync.set(defaultSettings)
		
		console.log "Options initialized:", defaultSettings
		
		if details.reason === 'install'
			console.log "Extension installed! Default settings applied."
			await browser.tabs.create({url: "https://save.hugocollin.com/tutorial"})
		elif details.reason === 'update'
			const previousVersion = details.previousVersion
			console.log "Extension updated from version {previousVersion}"
			await browser.tabs.create({url: "https://save.hugocollin.com/update"})

	catch error
		console.error "Error setting default options:", error

	await browser.runtime.setUninstallURL 'https://save.hugocollin.com/uninstalled'
	console.log 'Uninstall survey URL set'


actionAPI.onClicked.addListener do(currentTabInfos)
	console.info "Icon clicked"
	launchScraping currentTabInfos

browser.runtime.onMessage.addListener do(message, sender, sendResponse)
	if message.type === 'AUTO_EXPORT'
		const tab = sender.tab
		if tab and tab.id
			console.log "Auto-exporting tab:", tab.id, tab.url
			launchScraping(tab)
			sendResponse({ success: true })
		else
			sendResponse({ success: false, error: 'no tab' })
		return true
	
	return false

initBrowserInterface!
