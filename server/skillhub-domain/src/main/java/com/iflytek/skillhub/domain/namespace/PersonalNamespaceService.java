package com.iflytek.skillhub.domain.namespace;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Ensures every active user has a personal namespace for publishing skills.
 * Personal namespaces use the user's ID as the slug (e.g. @user_xxx).
 */
@Service
public class PersonalNamespaceService {

    private final NamespaceRepository namespaceRepository;
    private final NamespaceMemberRepository namespaceMemberRepository;

    public PersonalNamespaceService(NamespaceRepository namespaceRepository,
                                    NamespaceMemberRepository namespaceMemberRepository) {
        this.namespaceRepository = namespaceRepository;
        this.namespaceMemberRepository = namespaceMemberRepository;
    }

    /**
     * Creates a personal namespace for the user if one does not already exist.
     * The slug is derived from the user ID to guarantee uniqueness.
     *
     * @param userId    the user's ID (e.g. "usr_xxx")
     * @param username  the user's display name for the namespace
     */
    @Transactional
    public void ensurePersonalNamespace(String userId, String username) {
        String slug = userId;
        if (namespaceRepository.findBySlug(slug).isPresent()) {
            // Already has a personal namespace — just ensure membership
            Namespace existing = namespaceRepository.findBySlug(slug).get();
            namespaceMemberRepository.findByNamespaceIdAndUserId(existing.getId(), userId)
                    .orElseGet(() -> namespaceMemberRepository.save(
                            new NamespaceMember(existing.getId(), userId, NamespaceRole.OWNER)
                    ));
            return;
        }

        Namespace namespace = new Namespace(slug, username != null ? username : userId, userId);
        namespace.setType(NamespaceType.PERSONAL);
        namespace = namespaceRepository.save(namespace);

        namespaceMemberRepository.save(
                new NamespaceMember(namespace.getId(), userId, NamespaceRole.OWNER)
        );
    }
}
