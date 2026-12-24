//
//  OnboardingViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import UIKit

class OnboardingViewController: UIViewController {
    
    var onFinish: (() -> Void)?
    
    private let pageControl = UIPageControl()
    private let nextButton = UIButton()
    private let skipButton = UIButton()
    private let sampleButton = UIButton()
    
    private let pageScrollView = UIScrollView()
    private let pagesStack = UIStackView()
    
    private struct Page {
        let icon: String
        let title: String
        let subtitle: String
    }
    
    private let pages: [Page] = [
        Page(icon: "building.2.crop.circle",
             title: "Create a Company",
             subtitle: "Start by adding each business you run\nwith your partners — like Car Wash or Decor Sales."),
        Page(icon: "person.2.circle",
             title: "Add Partners",
             subtitle: "Add every partner who invests\nor receives money in the company."),
        Page(icon: "arrow.up.arrow.down.circle",
             title: "Record Investments",
             subtitle: "Log every investment and return\nwith date, amount, category, and receipt photo."),
        Page(icon: "checkmark.seal.circle",
             title: "See Who Owes Whom",
             subtitle: "The app calculates the fair share\nand tells you exactly who should pay whom.")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        setupPages()
        setupControls()
        setupLayout()
        updateLastPageUI()
    }
    
    private func setupPages() {
        pageScrollView.isPagingEnabled = true
        pageScrollView.showsHorizontalScrollIndicator = false
        pageScrollView.delegate = self
        pageScrollView.translatesAutoresizingMaskIntoConstraints = false
        
        pagesStack.axis = .horizontal
        pagesStack.distribution = .fillEqually
        pagesStack.translatesAutoresizingMaskIntoConstraints = false
        
        // 1. Add scroll view to the view hierarchy first
        view.addSubview(pageScrollView)
        
        // 2. Add stack to the scroll view
        pageScrollView.addSubview(pagesStack)
        
        // 3. Now add page containers and apply width constraints
        for page in pages {
            let container = makePageView(page)
            pagesStack.addArrangedSubview(container)
            container.widthAnchor.constraint(equalTo: pageScrollView.frameLayoutGuide.widthAnchor).isActive = true
        }
        
        NSLayoutConstraint.activate([
            pagesStack.topAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.topAnchor),
            pagesStack.leadingAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.leadingAnchor),
            pagesStack.trailingAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.trailingAnchor),
            pagesStack.bottomAnchor.constraint(equalTo: pageScrollView.contentLayoutGuide.bottomAnchor),
            pagesStack.heightAnchor.constraint(equalTo: pageScrollView.frameLayoutGuide.heightAnchor),
            
            pageScrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            pageScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pageScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -160)
        ])
    }
    
    private func makePageView(_ page: Page) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iconView = UIImageView()
        iconView.image = UIImage(systemName: page.icon,
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 80, weight: .regular))
        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.text = page.title
        titleLabel.font = .systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = page.subtitle
        subtitleLabel.font = .preferredFont(forTextStyle: .body)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        
        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -32)
        ])
        
        return container
    }
    
    private func setupControls() {
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .systemBlue
        pageControl.pageIndicatorTintColor = .systemGray4
        pageControl.addTarget(self, action: #selector(pageControlChanged), for: .valueChanged)
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        
        var nextConfig = UIButton.Configuration.filled()
        nextConfig.title = "Next"
        nextConfig.cornerStyle = .large
        nextConfig.baseBackgroundColor = .systemBlue
        nextConfig.baseForegroundColor = .white
        nextConfig.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
        nextButton.configuration = nextConfig
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        
        skipButton.setTitle("Skip", for: .normal)
        skipButton.setTitleColor(.secondaryLabel, for: .normal)
        skipButton.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        skipButton.translatesAutoresizingMaskIntoConstraints = false
        skipButton.addTarget(self, action: #selector(finishOnboarding), for: .touchUpInside)
        
        var sampleConfig = UIButton.Configuration.tinted()
        sampleConfig.title = "Load Sample Data First"
        sampleConfig.image = UIImage(systemName: "sparkles")
        sampleConfig.imagePadding = 8
        sampleConfig.cornerStyle = .large
        sampleConfig.baseForegroundColor = .systemBlue
        sampleConfig.baseBackgroundColor = .systemBlue
        sampleConfig.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
        sampleButton.configuration = sampleConfig
        sampleButton.translatesAutoresizingMaskIntoConstraints = false
        sampleButton.addTarget(self, action: #selector(loadSampleDataTapped), for: .touchUpInside)
        sampleButton.isHidden = true
    }
    
    private func setupLayout() {
        view.addSubview(pageControl)
        view.addSubview(nextButton)
        view.addSubview(skipButton)
        view.addSubview(sampleButton)
        
        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -16),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            nextButton.bottomAnchor.constraint(equalTo: sampleButton.topAnchor, constant: -12),
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            nextButton.heightAnchor.constraint(equalToConstant: 50),
            
            sampleButton.bottomAnchor.constraint(equalTo: skipButton.topAnchor, constant: -8),
            sampleButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            sampleButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            sampleButton.heightAnchor.constraint(equalToConstant: 44),
            
            skipButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            skipButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            skipButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    // MARK: - Actions
    
    @objc private func nextTapped() {
        let nextPage = pageControl.currentPage + 1
        if nextPage >= pages.count {
            finishOnboarding()
            return
        }
        let offset = CGPoint(x: CGFloat(nextPage) * pageScrollView.bounds.width, y: 0)
        pageScrollView.setContentOffset(offset, animated: true)
        pageControl.currentPage = nextPage
        updateLastPageUI()
    }
    
    @objc private func pageControlChanged() {
        let offset = CGPoint(x: CGFloat(pageControl.currentPage) * pageScrollView.bounds.width, y: 0)
        pageScrollView.setContentOffset(offset, animated: true)
        updateLastPageUI()
    }
    
    private func updateLastPageUI() {
        let isLast = pageControl.currentPage == pages.count - 1
        nextButton.configuration?.title = isLast ? "Get Started" : "Next"
        sampleButton.isHidden = !isLast
    }
    
    @objc private func loadSampleDataTapped() {
        SampleDataLoader.loadSampleData()
        finishOnboarding()
    }
    
    @objc private func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: "onboardingCompleted")
        onFinish?()
    }
}

extension OnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard scrollView == pageScrollView else { return }
        let page = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
        pageControl.currentPage = page
        updateLastPageUI()
    }
}
