// StoryTV.ai Enhanced Type Definitions for iOS Compatibility

// Core Video Types
export type VideoResolution = '480p' | '720p' | '1080p' | '1440p' | '4K';
export type AspectRatio = '16:9' | '4:3' | '1:1' | '3:4' | '9:16' | '21:9';
export type VideoQuality = 'auto' | 'high' | 'medium' | 'low';
export type ConnectionType = 'wifi' | 'cellular' | '5g' | 'offline';
export type AppLifecycleState = 'active' | 'background' | 'inactive';

// Enhanced User Video Interface for iOS Core Data compatibility
export interface UserVideo {
  id: string;
  url: string;
  thumbnail?: string;
  prompt: string;
  originalPrompt: string;
  metadata: VideoMetadata;
  createdAt: Date;
  updatedAt?: Date;
  duration: number;
  fileSize?: number;
  localPath?: string; // For iOS offline storage
  isCached: boolean;
  isDownloaded: boolean;
  syncStatus: 'synced' | 'pending' | 'failed';
  tags?: string[];
  isFavorite: boolean;
  viewCount: number;
  lastViewedAt?: Date;
}

export interface VideoMetadata {
  model: string;
  resolution: VideoResolution;
  aspectRatio: AspectRatio;
  fps: number;
  bitrate?: number;
  codec?: string;
  safetyTransformations: string[];
  gRatedCompliant: boolean;
  parentalRating: 'G' | 'PG' | 'PG-13' | 'R';
  contentWarnings?: string[];
  generationTime?: number;
  cost?: number;
}

// App Configuration for iOS
export interface AppConfig {
  version: string;
  buildNumber: string;
  apiEndpoints: {
    runpod: string;
    replicate: string;
    fallback: string;
    backup?: string;
  };
  storage: {
    maxLocalVideos: number;
    maxStorageSize: number; // in bytes
    cacheExpiry: number; // in milliseconds
    enableAutoCleanup: boolean;
  };
  safety: {
    enabled: boolean;
    strictMode: boolean;
    parentalControls: boolean;
    contentFiltering: boolean;
    reportingEnabled: boolean;
  };
  performance: {
    enableBackgroundSync: boolean;
    adaptiveQuality: boolean;
    preloadThumbnails: boolean;
    maxConcurrentRequests: number;
  };
  ios: {
    enableHapticFeedback: boolean;
    enableBackgroundAppRefresh: boolean;
    cameraPermission: boolean;
    photosPermission: boolean;
    notificationPermission: boolean;
  };
}

// Enhanced Message Interface
export interface Message {
  id: string;
  role: 'user' | 'assistant' | 'system';
  content: string;
  type: 'text' | 'video' | 'image' | 'error' | 'info';
  timestamp: Date;
  metadata?: {
    videoUrl?: string;
    predictionId?: string;
    progress?: number;
    status?: string;
    videoId?: string;
    duration?: number;
    thumbnailUrl?: string;
  };
  isEncrypted?: boolean;
  deviceId?: string;
}

export interface VideoGenerationOptions {
  prompt: string;
  duration?: number;
  resolution?: VideoResolution;
  aspectRatio?: AspectRatio;
  fps?: number;
  quality?: VideoQuality;
  cameraFixed?: boolean;
  seed?: number;
  style?: string;
  enhancePrompt?: boolean;
  safetyMode?: 'strict' | 'moderate' | 'off';
  priority?: 'high' | 'normal' | 'low';
  deviceCapabilities?: {
    maxResolution: VideoResolution;
    preferredFormat: string;
    memoryConstraint: number;
  };
}

export interface VideoGenerationResponse {
  id: string;
  status: 'starting' | 'processing' | 'succeeded' | 'failed' | 'canceled' | 'queued';
  output?: string | string[];
  error?: string;
  progress?: number;
  logs?: string;
  estimatedCompletion?: Date;
  queuePosition?: number;
  cost?: number;
  metadata?: VideoMetadata;
}

export interface PollingOptions {
  maxAttempts?: number;
  intervalMs?: number;
  timeoutMs?: number;
  exponentialBackoff?: boolean;
  maxBackoffMs?: number;
  retryOnError?: boolean;
  persistentPolling?: boolean;
  onProgress?: (status: PollingStatus) => void;
  onStatusChange?: (oldStatus: string, newStatus: string) => void;
  onError?: (error: AppError) => void;
}

export interface PollingStatus {
  id: string;
  status: 'pending' | 'in_progress' | 'completed' | 'failed' | 'timeout' | 'cancelled';
  progress: number;
  message?: string;
  data?: any;
  error?: string;
  startTime: number;
  lastUpdate: number;
  attempts: number;
  estimatedTimeRemaining?: number;
  networkLatency?: number;
  serverLoad?: 'low' | 'medium' | 'high';
}

export interface ReplicateConfig {
  apiToken: string;
  baseUrl: string;
  model: string;
  version: string;
  timeout?: number;
  retryAttempts?: number;
  rateLimiting?: {
    requestsPerMinute: number;
    burstLimit: number;
  };
}

// Enhanced Chat State
export interface ChatState {
  isOpen: boolean;
  isLoading: boolean;
  messages: Message[];
  currentInput: string;
  mode: 'chat' | 'video' | 'image';
  typingIndicator: boolean;
  lastActivity: Date;
  unreadCount: number;
  connectionStatus: 'connected' | 'disconnected' | 'reconnecting';
}

// State Management Interfaces
export interface AppState {
  user: UserState;
  videos: VideoState;
  generation: GenerationState;
  ui: UIState;
  network: NetworkState;
  storage: StorageState;
  safety: SafetyState;
}

export interface UserState {
  id: string;
  isAuthenticated: boolean;
  preferences: UserPreferences;
  subscription: SubscriptionInfo;
  stats: UserStats;
  parentalControls: ParentalControlsState;
}

export interface VideoState {
  userVideos: UserVideo[];
  currentVideo?: UserVideo;
  isLoading: boolean;
  error?: string;
  totalStorage: number;
  availableStorage: number;
  syncStatus: 'idle' | 'syncing' | 'error';
  lastSyncTime?: Date;
  downloadQueue: string[];
  uploadQueue: string[];
}

export interface GenerationState {
  isGenerating: boolean;
  currentRequest?: VideoGenerationOptions;
  progress: number;
  queuePosition: number;
  estimatedWaitTime?: number;
  history: VideoGenerationResponse[];
  dailyUsage: {
    count: number;
    limit: number;
    resetTime: Date;
  };
}

export interface UIState {
  theme: 'light' | 'dark' | 'auto';
  orientation: 'portrait' | 'landscape';
  activeTab: string;
  modals: { [key: string]: boolean };
  notifications: UINotification[];
  hapticFeedback: boolean;
  animations: boolean;
}

export interface NetworkState {
  isOnline: boolean;
  connectionType: ConnectionType;
  speed: 'fast' | 'medium' | 'slow';
  latency: number;
  retryQueue: NetworkRequest[];
  lastConnected?: Date;
}

export interface StorageState {
  totalSpace: number;
  usedSpace: number;
  availableSpace: number;
  cacheSize: number;
  videoCount: number;
  lastCleanup?: Date;
  autoCleanupEnabled: boolean;
}

export interface SafetyState {
  enabled: boolean;
  strictMode: boolean;
  parentalControls: boolean;
  blockedWords: string[];
  safetyScore: number;
  violations: SafetyViolation[];
}

// Supporting Interfaces
export interface UserPreferences {
  videoQuality: VideoQuality;
  autoDownload: boolean;
  cellularDataUsage: boolean;
  notificationsEnabled: boolean;
  hapticFeedback: boolean;
  language: string;
  region: string;
  parentalControlsPin?: string;
}

export interface SubscriptionInfo {
  tier: 'free' | 'premium' | 'pro';
  status: 'active' | 'expired' | 'cancelled';
  expiresAt?: Date;
  features: string[];
  limits: {
    dailyGenerations: number;
    storageLimit: number;
    qualityLimit: VideoResolution;
  };
}

export interface UserStats {
  totalVideosCreated: number;
  totalWatchTime: number;
  favoriteCount: number;
  shareCount: number;
  downloadCount: number;
  accountCreated: Date;
  lastLogin: Date;
}

export interface ParentalControlsState {
  enabled: boolean;
  pin?: string;
  restrictedWords: string[];
  allowedCategories: string[];
  timeRestrictions: {
    enabled: boolean;
    startTime: string;
    endTime: string;
    days: number[];
  };
  contentRatingLimit: 'G' | 'PG' | 'PG-13';
}

export interface UINotification {
  id: string;
  type: 'success' | 'error' | 'warning' | 'info';
  title: string;
  message: string;
  timestamp: Date;
  duration?: number;
  action?: {
    label: string;
    callback: () => void;
  };
  persistent: boolean;
}

export interface NetworkRequest {
  id: string;
  url: string;
  method: string;
  data?: any;
  headers?: Record<string, string>;
  timestamp: Date;
  retryCount: number;
  maxRetries: number;
}

export interface SafetyViolation {
  id: string;
  type: 'content' | 'behavior' | 'spam';
  severity: 'low' | 'medium' | 'high' | 'critical';
  description: string;
  timestamp: Date;
  resolved: boolean;
  action: 'warn' | 'block' | 'report';
}

// Error Handling Types
export interface AppError {
  type: 'NETWORK' | 'VALIDATION' | 'STORAGE' | 'API' | 'SAFETY' | 'PERMISSION' | 'SYSTEM';
  severity: 'low' | 'medium' | 'high' | 'critical';
  code: string;
  message: string;
  details?: string;
  stack?: string;
  operation?: string;
  timestamp: Date;
  recoverable: boolean;
  retryable: boolean;
  userId?: string;
  deviceId?: string;
  context?: Record<string, any>;
}

// Content Safety Types
export interface SafetyResult {
  isValid: boolean;
  confidence: number;
  safePrompt: string;
  wasModified: boolean;
  transformations: string[];
  warnings: string[];
  severity: 'safe' | 'caution' | 'unsafe';
  categories: string[];
  message?: string;
}

export interface ContentFilter {
  id: string;
  name: string;
  enabled: boolean;
  severity: 'low' | 'medium' | 'high';
  patterns: string[];
  replacements: Record<string, string>;
  exceptions: string[];
}

// iOS Integration Types
export interface iOSFeatures {
  // Camera integration
  capturePhoto(): Promise<string>;
  recordVideo(): Promise<string>;
  
  // Photo library
  selectFromPhotos(): Promise<string>;
  saveToPhotos(url: string): Promise<boolean>;
  
  // Haptic feedback
  lightHaptic(): void;
  mediumHaptic(): void;
  heavyHaptic(): void;
  
  // Background processing
  registerBackgroundTask(): Promise<number>;
  endBackgroundTask(taskId: number): void;
  
  // System integration
  openSettings(): void;
  requestPermissions(type: 'camera' | 'photos' | 'notifications'): Promise<boolean>;
  shareContent(content: ShareContent): Promise<void>;
}

export interface ShareContent {
  type: 'video' | 'text' | 'url';
  title: string;
  url?: string;
  text?: string;
  videoUrl?: string;
  thumbnailUrl?: string;
}

// Core Data Models for iOS
export interface CoreDataUserVideo {
  // Core Data attributes
  id: string; // @NSManaged var id: String
  createdAt: Date; // @NSManaged var createdAt: Date
  updatedAt: Date; // @NSManaged var updatedAt: Date
  url: string; // @NSManaged var url: String?
  localPath?: string; // @NSManaged var localPath: String?
  prompt: string; // @NSManaged var prompt: String
  originalPrompt: string; // @NSManaged var originalPrompt: String
  duration: number; // @NSManaged var duration: Double
  fileSize: number; // @NSManaged var fileSize: Int64
  isCached: boolean; // @NSManaged var isCached: Bool
  isDownloaded: boolean; // @NSManaged var isDownloaded: Bool
  isFavorite: boolean; // @NSManaged var isFavorite: Bool
  viewCount: number; // @NSManaged var viewCount: Int32
  
  // Relationships
  metadata?: VideoMetadata; // @NSManaged var metadata: VideoMetadata?
  tags?: string[]; // @NSManaged var tags: NSSet?
}

// Request/Response Types
export interface RequestOptions {
  method: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  headers?: Record<string, string>;
  body?: any;
  timeout?: number;
  retries?: number;
  cache?: boolean;
}

// Sync Types
export interface SyncItem {
  id: string;
  type: 'video' | 'metadata' | 'preference';
  action: 'create' | 'update' | 'delete';
  data: any;
  timestamp: Date;
  priority: 'high' | 'medium' | 'low';
  retryCount: number;
}

// Action Types for State Management
export type VideoAction =
  | { type: 'ADD_VIDEO'; payload: UserVideo }
  | { type: 'UPDATE_VIDEO'; payload: { id: string; updates: Partial<UserVideo> } }
  | { type: 'DELETE_VIDEO'; payload: string }
  | { type: 'SET_VIDEOS'; payload: UserVideo[] }
  | { type: 'SET_LOADING'; payload: boolean }
  | { type: 'SET_ERROR'; payload: string | null }
  | { type: 'UPDATE_STORAGE'; payload: { total: number; used: number } }
  | { type: 'SET_SYNC_STATUS'; payload: 'idle' | 'syncing' | 'error' };

export type GenerationAction =
  | { type: 'START_GENERATION'; payload: VideoGenerationOptions }
  | { type: 'UPDATE_PROGRESS'; payload: number }
  | { type: 'SET_QUEUE_POSITION'; payload: number }
  | { type: 'GENERATION_COMPLETE'; payload: VideoGenerationResponse }
  | { type: 'GENERATION_FAILED'; payload: string }
  | { type: 'CANCEL_GENERATION' };

export type UIAction =
  | { type: 'SET_THEME'; payload: 'light' | 'dark' | 'auto' }
  | { type: 'SET_ORIENTATION'; payload: 'portrait' | 'landscape' }
  | { type: 'TOGGLE_MODAL'; payload: { modal: string; visible: boolean } }
  | { type: 'ADD_NOTIFICATION'; payload: UINotification }
  | { type: 'REMOVE_NOTIFICATION'; payload: string };